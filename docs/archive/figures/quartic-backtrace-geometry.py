# 2026-12-21: writes quartic-backtrace-geometry.svg, the schematic of the quartic back-tracing (docs/BACKTRACING.md,
# section 2). The drawing is computed, so that it obeys the law of reflection: the track, E, V on the sphere, the flat
# mirror, D and its image D'. It prints the check of the drawing: the law of reflection and the quartic at
# t = Tan[alpha/2] (both 0 to rounding). Run:  python docs/figures/quartic-backtrace-geometry.py
import math, os, sys

out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "quartic-backtrace-geometry.svg")

R = 400.0                       # radius of the spherical mirror
C = (0.0, 0.0)                  # its centre
yTrack = -60.0                  # the track: the line y = yTrack, direction +x
E = (130.0, yTrack)             # assumed emission point
thetaC = math.radians(14.0)     # Cherenkov angle, exaggerated for the drawing

def add(a, b): return (a[0] + b[0], a[1] + b[1])
def sub(a, b): return (a[0] - b[0], a[1] - b[1])
def mul(s, a): return (s * a[0], s * a[1])
def dot(a, b): return a[0] * b[0] + a[1] * b[1]
def norm(a): return math.hypot(a[0], a[1])
def unit(a): return mul(1.0 / norm(a), a)
def ang(a): return math.degrees(math.atan2(a[1], a[0]))

# photon from E at thetaC above the track, to V on the sphere |X - C| = R
u = (math.cos(thetaC), math.sin(thetaC))
b = dot(u, sub(E, C)); cc = dot(sub(E, C), sub(E, C)) - R * R
s = -b + math.sqrt(b * b - cc)
V = add(E, mul(s, u))
# reflection at V (normal through C)
n = unit(sub(C, V))
r = sub(u, mul(2 * dot(u, n), n))
Dp = add(V, mul(205.0, r))       # D': where the photon would go without the flat mirror
F = add(V, mul(120.0, r))        # the reflection point on the flat mirror
out_dir = unit((0.18, 1.0))      # direction after the flat mirror (up, to the photodetectors)
nf = unit(sub(out_dir, r))       # normal of the flat mirror
D = sub(Dp, mul(2 * dot(sub(Dp, F), nf), nf))   # the real hit: D' reflected through the flat plane

q = norm(sub(E, C)); p = norm(sub(Dp, C))
aE, aV, aD = ang(sub(E, C)), ang(sub(V, C)), ang(sub(Dp, C))
alpha, beta = aV - aE, aD - aV
# check the law of reflection on the drawing: Sin[alpha] (R/p - Cos[beta]) == Sin[beta] (R/q - Cos[alpha])
ra, rb = math.radians(alpha), math.radians(beta)
lhs = math.sin(ra) * (R / p - math.cos(rb)); rhs = math.sin(rb) * (R / q - math.cos(ra))
print("alpha %.3f beta %.3f Theta %.3f deg; law of reflection residual %.2e" % (alpha, beta, alpha + beta, lhs - rhs))
# the quartic in t = Tan[alpha/2]
T = math.radians(alpha + beta); A = R * (1 / p + math.cos(T) / q); B = (R / q) * math.sin(T); t = math.tan(ra / 2)
quartic = (B + math.sin(T)) * t**4 + (2 * A + 4 * math.cos(T)) * t**3 - 6 * math.sin(T) * t**2 + (2 * A - 4 * math.cos(T)) * t + (math.sin(T) - B)
print("quartic at t = Tan[alpha/2]: %.2e" % quartic)

# ---- SVG: math coordinates (y up) to SVG (y down)
sc = 1.55
x0, y0 = -110.0, 200.0           # math coordinates of the top-left corner
W, H = 920, 570
def P(a): return ((a[0] - x0) * sc, (y0 - a[1]) * sc)
def fmt(a): x, y = P(a); return "%.1f,%.1f" % (x, y)

el = []
def line(a, bb, cls): el.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" class="%s"/>' % (*P(a), *P(bb), cls))
def text(a, s, cls="lab", dx=0, dy=0, anchor="start"):
    x, y = P(a)
    el.append('<text x="%.1f" y="%.1f" class="%s" text-anchor="%s">%s</text>' % (x + dx, y + dy, cls, anchor, s))
def dot_(a, cls="pt"): x, y = P(a); el.append('<circle cx="%.1f" cy="%.1f" r="3.6" class="%s"/>' % (x, y, cls))
def delta(a1, a2): return (a2 - a1 + 180.0) % 360.0 - 180.0     # the short way from a1 to a2, in (-180, 180]
def mid(a1, a2): return a1 + delta(a1, a2) / 2
def arc(center, rad, a1, a2, cls):
    # the short arc between the directions a1 and a2 (degrees, math coordinates)
    d_ = delta(a1, a2)
    p1 = add(center, (rad * math.cos(math.radians(a1)), rad * math.sin(math.radians(a1))))
    p2 = add(center, (rad * math.cos(math.radians(a1 + d_)), rad * math.sin(math.radians(a1 + d_))))
    large = 0
    sweep = 0 if d_ > 0 else 1    # y flipped: counter-clockwise in math is sweep 0 in SVG
    el.append('<path d="M %s A %.1f %.1f 0 %d %d %s" class="%s"/>' % (fmt(p1), rad * sc, rad * sc, large, sweep, fmt(p2), cls))
def polar(center, rad, a): return add(center, (rad * math.cos(math.radians(a)), rad * math.sin(math.radians(a))))

# spherical mirror (arc of the circle of radius R)
arc(C, R, -16, 27, "mirror")
text(polar(C, R, 27), "spherical (primary) mirror: centre C, radius R", "lab", -10, -10, "end")
# track
line((-80, yTrack), (392, yTrack), "track")
text((392, yTrack), "track  t\u0302", "lab", -4, 18, "end")
# lines from C: CE (q), CV (R, the normal at V), CD' (p)
line(C, E, "aux"); line(C, V, "aux"); line(C, Dp, "aux")
text(add(C, mul(0.5, sub(E, C))), "q", "sym", 2, 18)
text(add(C, mul(0.62, sub(Dp, C))), "p", "sym", -4, -8)
text(add(C, mul(0.58, sub(V, C))), "R", "sym", 0, -7)
# angles at C
arc(C, 70, aE, aV, "ang"); text(polar(C, 78, (aE + aV) / 2), "\u03b1", "sym", 2, 6)
arc(C, 70, aV, aD, "ang"); text(polar(C, 78, (aV + aD) / 2), "\u03b2", "sym", 2, 6)
arc(C, 112, aE, aD, "angTheta"); text(polar(C, 128, mid(aE, aD) - 4), "\u0398 = \u03b1 + \u03b2", "sym", 4, 6)
# photon: E -> V -> F -> D; dashed F -> D' (without the flat mirror)
line(E, V, "photon"); line(V, F, "photon"); line(F, D, "photonArrow"); line(F, Dp, "image")
# angles: thetaC at E, equal angles at V
arc(E, 52, 0, math.degrees(thetaC), "ang"); text(polar(E, 60, math.degrees(thetaC) / 2), "\u03b8c", "sym", 2, 6)
aVE, aVC, aVD = ang(sub(E, V)), ang(sub(C, V)), ang(sub(Dp, V))
arc(V, 46, aVD, aVC, "ang"); arc(V, 52, aVC, aVE, "ang")
text(polar(V, 60, mid(aVD, aVC)), "\u03b3", "sym", -10, 2)
text(polar(V, 66, mid(aVC, aVE)), "\u03b3", "sym", -10, 10)
text(V, "V", "pname", 10, 0)
# flat mirror through F, perpendicular to nf
tf = (-nf[1], nf[0])
line(add(F, mul(-48, tf)), add(F, mul(48, tf)), "flat")
text(add(F, mul(48, tf)), "flat (secondary) mirror", "lab", -8, 0, "end")
# photodetector plane through D, perpendicular to out_dir
td = (-out_dir[1], out_dir[0])
line(add(D, mul(-60, td)), add(D, mul(60, td)), "pd")
text(add(D, mul(60, td)), "photodetector plane", "lab", -6, -8, "end")
# points
for pt in (C, E, V, D): dot_(pt)
dot_(Dp, "ptImage")
text(C, "C", "pname", -18, 5)
text(E, "E", "pname", -6, 20)
text(D, "D", "pname", 10, 4)
text(Dp, "D\u2032", "pname", -26, 4)

legend = [
  "E: assumed emission point on the track (fracOfTrackPath: the fraction of its path); D: hit on the focal surface;",
  "D\u2032: image of D through the flat mirror(s); V: reflection point on the sphere; \u03b3: incidence = reflection.",
  "q = |E \u2212 C|,  p = |D\u2032 \u2212 C|,  \u0398 = angle ECD\u2032,  \u03b1 = angle ECV,  \u03b2 = \u0398 \u2212 \u03b1.",
  "sin \u03b1 (R/p \u2212 cos \u03b2) = sin \u03b2 (R/q \u2212 cos \u03b1)  \u2192  quartic in t = tan(\u03b1/2). Angles exaggerated."]
for i, s_ in enumerate(legend):
    el.append('<text x="14" y="%d" class="cap">%s</text>' % (H - 72 + 18 * i, s_))

style = """
  .mirror { stroke: #1f4e79; stroke-width: 4; fill: none; }
  .flat { stroke: #1f4e79; stroke-width: 4; }
  .pd { stroke: #555; stroke-width: 3; stroke-dasharray: 2 3; }
  .track { stroke: #333; stroke-width: 1.6; marker-end: url(#arrow); }
  .aux { stroke: #888; stroke-width: 1.1; stroke-dasharray: 5 4; }
  .photon { stroke: #c0392b; stroke-width: 2; }
  .photonArrow { stroke: #c0392b; stroke-width: 2; marker-end: url(#arrowRed); }
  .image { stroke: #c0392b; stroke-width: 1.4; stroke-dasharray: 6 4; opacity: 0.8; }
  .ang { stroke: #2e7d32; stroke-width: 1.4; fill: none; }
  .angTheta { stroke: #2e7d32; stroke-width: 1.0; fill: none; stroke-dasharray: 3 3; }
  .pt { fill: #000; }
  .ptImage { fill: #fff; stroke: #c0392b; stroke-width: 1.6; }
  text { font-family: 'Segoe UI', Arial, sans-serif; }
  .lab { font-size: 13px; fill: #333; }
  .sym { font-size: 16px; fill: #2e7d32; font-style: italic; }
  .pname { font-size: 16px; font-weight: bold; fill: #000; }
  .cap { font-size: 12.5px; fill: #333; }
"""
svg = ['<?xml version="1.0" encoding="UTF-8"?>',
  '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">' % (W, H, W, H),
  '<!-- 2026-12-21: schematic of the quartic back-tracing (docs/BACKTRACING.md, section 2). Computed geometry: the',
  '     photon obeys the law of reflection at V and at the flat mirror; angles exaggerated (thetaC 14 degrees). -->',
  '<defs>',
  '<marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#333"/></marker>',
  '<marker id="arrowRed" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#c0392b"/></marker>',
  '</defs>',
  '<style>' + style + '</style>',
  '<rect x="0" y="0" width="%d" height="%d" fill="#fff"/>' % (W, H)] + el + ['</svg>']
open(out, "w", encoding="utf-8", newline="\r\n").write("\n".join(svg) + "\n")
print("written", out)
