"""Ray-marched renderer for the two-antenna router artwork (needs numpy + Pillow)."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H, SS = 900, 780, 2

def rbox(p, b, r):
    q = np.abs(p) - (np.array(b) - r)
    return np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - r

def capsule(p, a, b, r1, r2):
    a, b = np.array(a), np.array(b)
    ba = b - a
    h = np.clip(((p - a) @ ba) / (ba @ ba), 0, 1)
    return np.linalg.norm(p - a - ba * h[..., None], axis=-1) - (r1 + (r2 - r1) * h)

def scene(p):
    body = rbox(p - [0, 0, 0], (1.55, .27, .88), .22)
    top = rbox(p - [0, .27, 0], (1.40, .035, .74), .03)
    ants = []
    for s in (-1, 1):
        base = capsule(p, (s*1.22, .02, -.88), (s*1.22, .30, -.92), .13, .12)
        rod = capsule(p, (s*1.22, .34, -.92), (s*1.52, 2.05, -.98), .105, .075)
        ants.append(np.minimum(base, rod))
    leds = np.min([rbox(p - [x, -.01, .882], (.045, .018, .012), .01) for x in (-.5, -.25, 0, .25, .5)], axis=0)
    d = np.stack([body, top, np.minimum(*ants), leds])
    return d.min(0), d.argmin(0)

def render(name, yaw):
    w, h = W*SS, H*SS
    target = np.array([0, .62, -.1])
    el = np.radians(22)
    cam = target + 11*np.array([np.sin(yaw)*np.cos(el), np.sin(el), np.cos(yaw)*np.cos(el)])
    f = (target - cam)/np.linalg.norm(target - cam)
    r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r)
    u = np.cross(r, f)
    x, y = np.meshgrid((np.arange(w)+.5 - w/2)/w, (h/2 - np.arange(h)-.5)/w)
    rd = f*2.55 + x[..., None]*r + y[..., None]*u
    rd = (rd/np.linalg.norm(rd, axis=-1, keepdims=True)).reshape(-1, 3)
    t = np.full(len(rd), 7.0); hit = np.zeros(len(rd), bool); live = np.arange(len(rd))
    for _ in range(140):
        d, _m = scene(cam + rd[live]*t[live, None])
        done = d < .0012
        hit[live[done]] = True
        t[live] += np.where(done, 0, d*.9)
        live = live[~done & (t[live] < 15)]
        if not len(live): break
    idx = np.where(hit)[0]
    p = cam + rd[idx]*t[idx, None]
    mat = scene(p)[1]
    e = .002
    n = np.stack([scene(p+o)[0] - scene(p-o)[0] for o in np.eye(3)*e], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
    key = np.array([-.45, .8, .55]); key /= np.linalg.norm(key)
    fill = np.array([.8, .25, .35]); fill /= np.linalg.norm(fill)
    sh = np.ones(len(p)); s = np.full(len(p), .03)
    for _ in range(40):
        d = scene(p + n*.004 + key*s[:, None])[0]
        sh = np.minimum(sh, np.clip(10*d/s, 0, 1)); s += np.clip(d, .02, .25)
    ao = np.clip(.45 + .55*sum(scene(p+n*k)[0]/k for k in (.06, .15, .3))/3, 0, 1)
    albedo = np.array([.90, .17, .13, .55])[mat]
    gloss = np.array([.22, .35, .30, .1])[mat]
    diff = .40 + .12*n[:, 1] + .46*np.clip(n@key, 0, 1)*(.35+.65*sh) + .16*np.clip(n@fill, 0, 1)
    half = key - rd[idx]; half /= np.linalg.norm(half, axis=-1, keepdims=True)
    spec = np.clip((n*half).sum(-1), 0, 1)**40 * gloss*sh
    col = albedo*diff*ao + spec
    # vent slots on the dark top panel
    vents = (mat == 1) & (n[:, 1] > .9) & (np.abs(p[:, 0]) < 1.1) & (np.abs(p[:, 2]) < .5) & (((p[:, 0] + p[:, 2]*.6) % .14) < .045)
    col[vents] *= .55
    rgba = np.zeros((w*h, 4))
    rgba[idx, :3] = np.clip(col, 0, 1)[:, None]; rgba[idx, 3] = 1
    router = Image.fromarray((rgba.reshape(h, w, 4)*255).astype(np.uint8)).resize((W, H), Image.LANCZOS)
    # soft contact shadow under the body
    foot = cam*0
    corners = [(a, -.42, b) for a, b in ((-1.5, -.8), (1.5, -.8), (1.5, .85), (-1.5, .85))]
    pts = []
    for c in corners:
        v = np.array(c) - cam
        z = v @ f
        pts.append((W/2 + 2.55*(v@r)/z*W, H/2 - 2.55*(v@u)/z*W))
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).polygon([(a, b+14) for a, b in pts], fill=75)
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow.putalpha(mask.filter(ImageFilter.GaussianBlur(24)))
    shadow.alpha_composite(router)
    shadow.save(f"assets/images/{name}.png", optimize=True)

render("router_main", np.radians(24))
render("router_front", 0.0)
