"""Cloud Name Keyring - Autodesk Fusion script.

Makes a cloud-shaped keyring with a name inlay:
  * the cloud grows with the name by adding puffs (not stretching), and its
    height follows the letter size, so every name stays in proportion
  * natural, lopsided puffs (one big off-centre puff, uneven sizes)
  * the name is separate bodies that drop into a shallow pocket and are glued in
  * DUO style: a big word in one font (e.g. Mint Lemon Serif) with a smaller
    script word (e.g. Mint Lemon Signature) laid across it, standing on top.
    The script drops through a matching cut-out in the big letters, so all
    the pieces sit in the same pocket and are glued in
  * works with ANY font installed on your computer (e.g. Mint Lemon), because
    the script measures the real text instead of guessing its width

Run it from Utilities > Add-Ins > Scripts and Add-Ins. A window asks for the
name, font and settings, then the keyring is built in a new design.
"""

import math
import traceback

import adsk.core
import adsk.fusion

CMD_ID = 'CloudNameKeyringCmd'
_handlers = []

# Default settings (mm unless noted). Change them here if you like.
DEFAULTS = {
    'style_mode': 'Duo: big word + script on top',
    'name': 'Olivia',         # the big word
    'font': 'Mint Lemon Serif',
    'caps': False,            # force the big word into CAPITALS
    'bold': False,
    'letter_size': 14.0,      # big word height in mm; the whole cloud scales with it
    'serif_bolden': 0.15,     # thicken the big word's thin lines
    'script': '',             # script word (blank = same as the big word)
    'script_font': 'Mint Lemon Signature',
    'script_lower': True,     # script in lower case, like the Mint Lemon sample
    'script_scale': 0.7,      # script size compared with the big word
    'script_y': 0.05,         # move script up (+) / down (-), x letter size
    'script_angle': 0.0,      # tilt of the script in degrees
    'tail_mode': 'Font swashes (Mint Lemon)',   # see TAIL_MODES
    'tail_length': 0.25,      # how far the tails reach past the big word (x its width)
    'tail_height': 0.3,       # where the tails join the script (0 bottom - 1 top)
    'tail_wave': 1.0,         # how wavy the tails are
    'script_raise': 1.0,      # how much higher the script stands than the big word
    'thickness': 4.0,         # cloud thickness
    'natural': 0.75,          # 0 = neat and even, 1 = wild and lopsided
    'style': 1,               # change for a different cloud shape
    'flip': False,            # mirror the cloud shape
    'bump_size': 1.0,         # how puffy the top bumps are
    'bump_density': 1.0,      # bigger = more, smaller bumps
    'padding': 1.0,           # space between name and edge
    'edge_round': 1.2,        # rounded top edge
    'pocket_depth': 1.0,      # how deep the name sinks in
    'letter_thickness': 2.2,  # total letter height (above pocket = stands proud)
    'clearance': 0.15,        # gap per side so the letters drop in
    'bolden': 0.3,            # thicken the script letters (mm added around each letter)
    'hole_side': 'Left',      # Left / Right / None
    'hole_diameter': 5.0,
    'hole_wall': 2.5,
    'layout': 'Print layout (letters beside cloud)',
}
LAYOUTS = ['Print layout (letters beside cloud)', 'Assembled (letters in pocket)']
MODES = ['Duo: big word + script on top', 'One font only']
TAIL_MODES = ['Font swashes (Mint Lemon)', 'Drawn tails', 'No tails']


def mint_lemon_swash(word):
    """Swap the first and last letters for Mint Lemon Signature's swash letters.
    The font keeps them at U+E000..E033: two per letter a-z, the even one with
    a tail out to the left (word start), the odd one with a tail to the right
    (word end). e.g. 'mint' -> U+E018 'in' U+E027."""
    idx = [i for i, c in enumerate(word) if 'a' <= c.lower() <= 'z']
    if not idx:
        return word
    chars = list(word)
    first, last = idx[0], idx[-1]
    if first == last:                    # one letter: tail on the right only
        chars[last] = chr(0xE001 + 2 * (ord(chars[last].lower()) - 97))
        return ''.join(chars)
    chars[first] = chr(0xE000 + 2 * (ord(chars[first].lower()) - 97))
    chars[last] = chr(0xE001 + 2 * (ord(chars[last].lower()) - 97))
    return ''.join(chars)

# ---------------------------------------------------------------------------
#  Cloud shape maths (no Fusion calls, all lengths in the same unit)
# ---------------------------------------------------------------------------


def _round(x):
    """Round half away from zero (like OpenSCAD)."""
    return math.floor(x + 0.5) if x >= 0 else -math.floor(-x + 0.5)


def cloud_layout(p, tw, th):
    """Work out the puff circles for a name of width tw and half-height th.

    p is a dict of settings in the same length unit as tw/th.
    Returns dict with circles [(x, y, r)], hull points, hole and bottom.
    Coordinates are relative to the centre of the name.
    """
    s = p['letter_size']
    style = p['style']
    nat = p['natural']
    fl = -1 if p['flip'] else 1

    def rnd(i):                       # repeatable -1..1 for a given style
        return math.fmod(math.sin(math.radians(i * 127.1 + style * 311.7)) * 43758.5453, 1.0)

    def r01(i):
        return abs(rnd(i))

    half = tw / 2
    clear = s * 0.30 * p['padding']
    inner = th + clear                # outline never comes closer than this

    # --- top puffs: more of them as the name gets longer ---
    top_R = s * 0.88 * p['bump_size']
    top_pitch = top_R * 1.55 / p['bump_density']
    top_span = max(0.0, tw - s * 0.4)
    n_top = max(2, int(_round(top_span / top_pitch)) + 1)
    top_p = top_span / (n_top - 1)

    hero_u = 0.22 + 0.15 * r01(8) if r01(7) < 0.5 else 0.63 + 0.15 * r01(8)
    hero2_u = 1 - hero_u + 0.1 * rnd(10)
    tilt = nat * 0.18 * rnd(9)

    def hero(i):
        n = max(1, n_top - 1)
        v = math.exp(-((i - hero_u * n) / 0.85) ** 2)
        if n_top >= 4:
            v += 0.45 * math.exp(-((i - hero2_u * n) / 0.8) ** 2)
        return v

    top_x = [fl * (-top_span / 2 + top_p * i
                   + top_p * 0.24 * nat * rnd(i + 40) * (0.5 if i in (0, n_top - 1) else 1))
             for i in range(n_top)]
    top_r = []
    for i in range(n_top):
        u = 0.5 if n_top == 1 else i / (n_top - 1)
        top_r.append(top_R * (1 - 0.12 * nat + 0.32 * nat * r01(i))
                     * (1 + (0.1 + 0.35 * nat) * hero(i))
                     * (1 + tilt * (u - 0.5)))

    def reach(i, j, x, r):
        return abs(x[j] - x[i]) * r[i] / (r[i] + r[j])

    def side_reach(i, x, r):
        n = len(x)
        return max(reach(i, i - 1, x, r) if i > 0 else 0,
                   reach(i, i + 1, x, r) if i < n - 1 else 0)

    top_y = []
    for i in range(n_top):
        h = min(side_reach(i, top_x, top_r), top_r[i] * 0.93)
        peak = inner + s * p['bump_size'] * (0.42 + 0.25 * nat * r01(i + 20) + 0.6 * nat * hero(i))
        top_y.append(max(inner - math.sqrt(top_r[i] ** 2 - h * h) + s * 0.06,
                         peak - top_r[i]))

    # --- bottom: flatter base with a few soft, uneven lumps ---
    bot_R = s * (0.55 + 0.25 * nat)
    bot_pitch = bot_R * (1.5 + 0.35 * nat)
    bot_span = tw + s * 0.4
    n_bot = max(3, int(_round(bot_span / bot_pitch)) + 1)
    bot_p = bot_span / (n_bot - 1)
    bot_r = [bot_R * (0.95 - 0.3 * nat + 0.6 * nat * r01(i + 80)) for i in range(n_bot)]
    bot_x = [fl * (-bot_span / 2 + bot_p * i + bot_p * 0.25 * nat * rnd(i + 60))
             for i in range(n_bot)]
    bot_y = []
    for i in range(n_bot):
        h = min(side_reach(i, bot_x, bot_r), bot_r[i] * (0.93 - 0.2 * nat))
        low = -inner - s * (0.1 + 0.22 * nat * r01(i + 100))
        bot_y.append(min(-inner + math.sqrt(bot_r[i] ** 2 - h * h) - s * 0.03,
                         low + bot_r[i]))

    # --- round end puffs, different on each side (0 = left, 1 = right) ---
    end_r = [inner * (1 + 0.28 * nat * r01(30 + k)) for k in (0, 1)]
    end_x = [half + s * (0.12 + 0.18 * nat * r01(34 + k)) for k in (0, 1)]
    end_y = [-s * 0.08 + s * 0.14 * nat * rnd(32 + k) for k in (0, 1)]
    ends = [(-end_x[0], end_y[0], end_r[0]), (end_x[1], end_y[1], end_r[1])]

    circles = list(zip(top_x, top_y, top_r)) + list(zip(bot_x, bot_y, bot_r)) + ends

    # --- keyring hole, in its own little puff at one end ---
    hole = None
    if p['hole_side'] != 'None':
        sgn = 1 if p['hole_side'] == 'Right' else -1
        k = 1 if sgn == 1 else 0
        hole_r = p['hole_diameter'] / 2
        gap = s * 0.25
        hlobe_r = max(s * 0.62, hole_r + p['hole_wall'])
        hlobe_dx = max(end_x[k] + end_r[k] * 0.45, half + gap + hlobe_r - p['hole_wall'])
        hole_dx = hlobe_dx - hlobe_r + p['hole_wall'] + hole_r
        hlobe_y = end_y[k] + s * 0.04
        circles.append((sgn * hlobe_dx, hlobe_y, hlobe_r))
        hole = (sgn * hole_dx, hlobe_y, hole_r)

    # centres of all puffs: their convex hull fills the middle of the cloud
    hull = convex_hull([(x, y) for x, y, _ in circles])
    bottom = min(y - r for x, y, r in circles)
    return {'circles': circles, 'hull': hull, 'hole': hole, 'bottom': bottom,
            'n_top': n_top}


def swash_tail(x_join, x_tip, y_join, s, wave=1.0):
    """Outline of one swash tail, as (upper, lower) point lists from tip to join.
    Shaped like the Mint Lemon sample: a long, gently waving pen stroke that
    thins out to a rounded tip."""
    n = 24
    L = x_tip - x_join
    amp = s * 0.08 * wave
    w_tip, w_mid, w_join = s * 0.025, s * 0.075, s * 0.05
    up, lo = [], []
    for k in range(n + 1):
        u = k / n                            # 0 = tip, 1 = join
        x = x_tip - L * u
        # sags in the middle, lifts at the tip and sweeps up into the letters
        y = y_join - amp * math.sin(math.pi * u ** 0.85) + amp * 0.3 * (1 - u) ** 3
        w = w_tip + (w_mid - w_tip) * math.sin(math.pi * min(u, 0.999) * 0.9) ** 0.8
        if u > 0.6:                          # settle to the letter's pen width
            w = w + (w_join - w) * ((u - 0.6) / 0.4)
        up.append((x, y + w / 2))
        lo.append((x, y - w / 2))
    return up, lo


def convex_hull(points):
    pts = sorted(set(points))
    if len(pts) <= 2:
        return pts

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    lower, upper = [], []
    for pt in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], pt) <= 0:
            lower.pop()
        lower.append(pt)
    for pt in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], pt) <= 0:
            upper.pop()
        upper.append(pt)
    return lower[:-1] + upper[:-1]


# ---------------------------------------------------------------------------
#  Fusion helpers
# ---------------------------------------------------------------------------


def _vi(v):
    return adsk.core.ValueInput.createByReal(v)


def _p3(x, y, z=0.0):
    return adsk.core.Point3D.create(x, y, z)


def _collection(items):
    coll = adsk.core.ObjectCollection.create()
    for it in items:
        coll.add(it)
    return coll


def _bbox_of(bodies):
    b = None
    for body in bodies:
        bb = body.boundingBox
        if b is None:
            b = [bb.minPoint.x, bb.minPoint.y, bb.minPoint.z, bb.maxPoint.x, bb.maxPoint.y, bb.maxPoint.z]
        else:
            b = [min(b[0], bb.minPoint.x), min(b[1], bb.minPoint.y), min(b[2], bb.minPoint.z),
                 max(b[3], bb.maxPoint.x), max(b[4], bb.maxPoint.y), max(b[5], bb.maxPoint.z)]
    return b


def _side_faces(bodies):
    """Faces that are not flat tops/bottoms (i.e. the walls of the letters)."""
    faces = []
    for body in bodies:
        for f in body.faces:
            ok, normal = f.evaluator.getNormalAtPoint(f.pointOnFace)
            if ok and abs(normal.z) < 0.5:
                faces.append(f)
    return faces


def _offset_faces(root, faces, dist):
    """Press-Pull style offset of faces. Returns True if it worked."""
    if not faces or abs(dist) < 1e-6:
        return True
    try:
        feats = root.features.offsetFacesFeatures
    except Exception:
        return False
    attempts = (lambda: feats.createInput(faces, _vi(dist)),
                lambda: feats.createInput(_collection(faces), _vi(dist)))
    for make in attempts:
        try:
            feats.add(make())
            return True
        except Exception:
            continue
    return False


def _fillet(root, edges, radius):
    """Constant-radius fillet; tries smaller radii if Fusion can't do it."""
    if not edges or radius <= 0:
        return 0
    for r in (radius, radius * 0.6, radius * 0.3):
        try:
            fi = root.features.filletFeatures.createInput()
            coll = _collection(edges)
            try:
                fi.edgeSetInputs.addConstantRadiusEdgeSet(coll, _vi(r), True)
            except Exception:
                fi.addConstantRadiusEdgeSet(coll, _vi(r), True)
            root.features.filletFeatures.add(fi)
            return r
        except Exception:
            continue
    return 0


def _move(root, bodies, dx, dy, dz):
    m = adsk.core.Matrix3D.create()
    m.translation = adsk.core.Vector3D.create(dx, dy, dz)
    _move_matrix(root, bodies, m)


def _move_matrix(root, bodies, m):
    feats = root.features.moveFeatures
    coll = _collection(bodies)
    try:
        mi = feats.createInput2(coll)
        mi.defineAsFreeMove(m)
    except Exception:
        mi = feats.createInput(coll, m)
    feats.add(mi)


def _overlaps(body, others):
    a = _bbox_of([body])
    for o in others:
        b = _bbox_of([o])
        if a[0] < b[3] and b[0] < a[3] and a[1] < b[4] and b[1] < a[4]:
            return True
    return False


def _cut_with_gap(root, targets, tools, gap):
    """Cut tools (grown by gap) out of each target, keeping the tools.
    Returns False if the gap could not be added (the cut still happens)."""
    grown = _offset_faces(root, _side_faces(tools), gap) if gap > 0 else True
    for t in targets:
        ci = root.features.combineFeatures.createInput(t, _collection(tools))
        ci.operation = adsk.fusion.FeatureOperations.CutFeatureOperation
        ci.isKeepToolBodies = True
        try:
            root.features.combineFeatures.add(ci)
        except Exception:
            pass                    # tool didn't touch this target
    if grown and gap > 0:
        return _offset_faces(root, _side_faces(tools), -gap)
    return grown


def _make_tail(root, plane, x_join, x_tip, y_join, s, wave, height, name):
    up, lo = swash_tail(x_join, x_tip, y_join, s, wave)
    sk = root.sketches.add(plane)
    sk.name = name
    z = plane.geometry.origin.z if hasattr(plane, 'geometry') else 0

    def sp(pt):
        return sk.modelToSketchSpace(_p3(pt[0], pt[1], z))

    splines = sk.sketchCurves.sketchFittedSplines
    a = splines.add(_collection([sp(q) for q in up]))
    b = splines.add(_collection([sp(q) for q in lo]))
    # flat end where it meets the letters, round end at the tip
    sk.sketchCurves.sketchLines.addByTwoPoints(a.endSketchPoint, b.endSketchPoint)
    tip = (up[0][0] + (s * 0.02 if x_tip > x_join else -s * 0.02), (up[0][1] + lo[0][1]) / 2)
    sk.sketchCurves.sketchArcs.addByThreePoints(a.startSketchPoint, sp(tip), b.startSketchPoint)
    prof = sk.profiles.item(0)
    ext = root.features.extrudeFeatures.addSimple(
        prof, _vi(height), adsk.fusion.FeatureOperations.NewBodyFeatureOperation)
    body = ext.bodies.item(0)
    body.name = name
    return body


def _make_text(root, plane, words, font, size, y, height, bold, prefix, notes):
    """Write words centred at (0, y) on plane and extrude them into bodies."""
    tsk = root.sketches.add(plane)
    tsk.name = prefix
    ti = tsk.sketchTexts.createInput2(words, size)
    ti.setAsMultiLine(_p3(-100, y - size * 2), _p3(100, y + size * 2),
                      adsk.core.HorizontalAlignments.CenterHorizontalAlignment,
                      adsk.core.VerticalAlignments.MiddleVerticalAlignment, 0)
    ti.fontName = font
    if bold:
        ti.textStyle = adsk.fusion.TextStyles.TextStyleBold
    text = tsk.sketchTexts.add(ti)
    if text.fontName != font:
        notes.append('Font "%s" was not found, Fusion used "%s". Check the exact font '
                     'name in Fusion\'s own Text tool.' % (font, text.fontName))
    ext = root.features.extrudeFeatures.addSimple(
        text, _vi(height), adsk.fusion.FeatureOperations.NewBodyFeatureOperation)
    bodies = [ext.bodies.item(i) for i in range(ext.bodies.count)]
    for i, b in enumerate(bodies):
        b.name = '%s %d' % (prefix, i + 1)
    return bodies


# ---------------------------------------------------------------------------
#  Build the keyring
# ---------------------------------------------------------------------------


def build(p):
    """p: settings with lengths in cm (Fusion's internal unit)."""
    app = adsk.core.Application.get()
    design = adsk.fusion.Design.cast(app.activeProduct)
    root = design.rootComponent
    notes = []

    T = p['thickness']
    z_base = T - p['pocket_depth']            # bottom of the pocket
    s = p['letter_size']

    # 1. The words, on a plane at the bottom of the pocket
    planes = root.constructionPlanes
    pi = planes.createInput()
    pi.setByOffset(root.xYConstructionPlane, _vi(z_base))
    text_plane = planes.add(pi)
    text_plane.name = 'Name plane'
    text_plane.isLightBulbOn = False

    duo = p['style_mode'] == MODES[0]
    big = p['name'].upper() if (duo and p['caps']) else p['name']
    letters = _make_text(root, text_plane, big, p['font'], s, 0.0,
                         p['letter_thickness'], p['bold'], 'Letter', notes)
    script = []
    if duo:
        sword = p['script'] or p['name']
        if p['script_lower']:
            sword = sword.lower()
        if p['tail_mode'] == TAIL_MODES[0] and not any(ord(c) >= 0xE000 for c in sword):
            sword = mint_lemon_swash(sword)
        script = _make_text(root, text_plane, sword, p['script_font'],
                            s * p['script_scale'], s * p['script_y'],
                            p['letter_thickness'] + p['script_raise'], False, 'Script', notes)
        if abs(p['script_angle']) > 0.01 and script:
            sb = _bbox_of(script)
            m = adsk.core.Matrix3D.create()
            m.setToRotation(math.radians(p['script_angle']), adsk.core.Vector3D.create(0, 0, 1),
                            _p3((sb[0] + sb[3]) / 2, (sb[1] + sb[4]) / 2, z_base))
            _move_matrix(root, script, m)
        if p['tail_mode'] == TAIL_MODES[1] and script:
            sb, lb = _bbox_of(script), _bbox_of(letters)
            reach = (lb[3] - lb[0]) * p['tail_length']
            yj = sb[1] + (sb[4] - sb[1]) * p['tail_height']
            sh = p['letter_thickness'] + p['script_raise']
            ov = s * 0.04                    # tuck the tail into the first/last letter
            try:
                script.append(_make_tail(root, text_plane, sb[0] + ov,
                                         min(lb[0], sb[0]) - reach, yj, s, p['tail_wave'],
                                         sh, 'Script tail L'))
                script.append(_make_tail(root, text_plane, sb[3] - ov,
                                         max(lb[3], sb[3]) + reach, yj, s, p['tail_wave'],
                                         sh, 'Script tail R'))
            except Exception:
                notes.append('Could not draw the swash tails:\n' + traceback.format_exc(limit=1))

    # 2. Thicken thin letters
    big_bolden = p['serif_bolden'] if duo else p['bolden']
    if big_bolden > 0 and not _offset_faces(root, _side_faces(letters), big_bolden):
        notes.append('Could not thicken the big letters. Try Bold, or a larger size.')
    if script and p['bolden'] > 0 and not _offset_faces(root, _side_faces(script), p['bolden']):
        notes.append('Could not thicken the script letters.')

    # 3. Measure the real words
    bb = _bbox_of(letters + script)
    cx, cy = (bb[0] + bb[3]) / 2, (bb[1] + bb[4]) / 2
    tw, th = bb[3] - bb[0], (bb[4] - bb[1]) / 2
    lay = cloud_layout(p, tw, th)

    # 4. Cloud outline: puff circles plus the hull of their centres
    csk = root.sketches.add(root.xYConstructionPlane)
    csk.name = 'Cloud'
    csk.isComputeDeferred = True
    circles = csk.sketchCurves.sketchCircles
    lines = csk.sketchCurves.sketchLines

    def sp(x, y):                              # model XY -> sketch space
        return csk.modelToSketchSpace(_p3(cx + x, cy + y, 0))

    for x, y, r in lay['circles']:
        circles.addByCenterRadius(sp(x, y), r)
    hull = lay['hull']
    for i in range(len(hull)):
        a, b2 = hull[i], hull[(i + 1) % len(hull)]
        lines.addByTwoPoints(sp(*a), sp(*b2))
    csk.isComputeDeferred = False

    profs = _collection([csk.profiles.item(i) for i in range(csk.profiles.count)])
    cext = root.features.extrudeFeatures.addSimple(
        profs, _vi(T), adsk.fusion.FeatureOperations.NewBodyFeatureOperation)
    cbodies = [cext.bodies.item(i) for i in range(cext.bodies.count)]
    cloud = cbodies[0]
    if len(cbodies) > 1:
        ci = root.features.combineFeatures.createInput(cloud, _collection(cbodies[1:]))
        ci.operation = adsk.fusion.FeatureOperations.JoinFeatureOperation
        root.features.combineFeatures.add(ci)
    cloud.name = 'Cloud'

    # 5. Soften the dips between puffs (vertical edges)
    vertical = []
    for e in cloud.edges:
        g = e.geometry
        if isinstance(g, adsk.core.Line3D):
            a, b2 = g.startPoint, g.endPoint
            if abs(a.x - b2.x) < 1e-6 and abs(a.y - b2.y) < 1e-6:
                vertical.append(e)
    if vertical and not _fillet(root, vertical, s * 0.16):
        notes.append('Could not soften the dips between the puffs.')

    # 6. Rounded top edge
    top = None
    for f in cloud.faces:
        ok, normal = f.evaluator.getNormalAtPoint(f.pointOnFace)
        if ok and normal.z > 0.99 and abs(f.pointOnFace.z - T) < 1e-4:
            top = f
    if top is not None and p['edge_round'] > 0:
        if not _fillet(root, [top.edges.item(i) for i in range(top.edges.count)],
                       min(p['edge_round'], T - 0.04)):
            notes.append('Could not round the top edge.')

    # 7. Keyring hole
    if lay['hole']:
        hx, hy, hr = lay['hole']
        hsk = root.sketches.add(root.xYConstructionPlane)
        hsk.name = 'Keyring hole'
        hsk.sketchCurves.sketchCircles.addByCenterRadius(
            hsk.modelToSketchSpace(_p3(cx + hx, cy + hy, 0)), hr)
        hi = root.features.extrudeFeatures.createInput(
            hsk.profiles.item(0), adsk.fusion.FeatureOperations.CutFeatureOperation)
        hi.setDistanceExtent(False, _vi(T + 0.1))
        hi.participantBodies = [cloud]
        root.features.extrudeFeatures.add(hi)

    # 8. Pocket: cut with every letter grown by the clearance, then shrink back
    clr = p['clearance']
    allp = letters + script
    if not _cut_with_gap(root, [cloud], allp, clr) and clr > 0:
        notes.append('Could not add the fit gap. In Bambu Studio give the letters '
                     'X-Y contour compensation of -%.2f mm.' % (clr * 10))

    # 9. Duo: cut the script's shape out of the big letters so it drops through
    if script:
        targets = [b for b in letters if _overlaps(b, script)]
        if targets and not _cut_with_gap(root, targets, script, clr):
            notes.append('Could not add the fit gap between script and big letters: '
                         'sand the script a little if it is tight.')
        script_names = set(b.name for b in script)
        letters = [b for b in root.bRepBodies
                   if b.name != 'Cloud' and b.name not in script_names and b.isVisible]

    # 10. Lay the letters beside the cloud for printing
    if p['layout'] == LAYOUTS[0]:
        lb = _bbox_of(letters)
        dy = (cy + lay['bottom']) - s * 0.8 - lb[4]
        _move(root, letters, 0, dy, -z_base)
        if script:
            sb = _bbox_of(script)
            dy2 = (lb[1] + dy) - s * 0.8 - sb[4]
            _move(root, script, 0, dy2, -z_base)

    app.activeViewport.fit()
    return lay, notes


# ---------------------------------------------------------------------------
#  Dialog
# ---------------------------------------------------------------------------


def _codes(text):
    """Turn {E001}-style codes (from FontDrop / Character Map) into the real
    characters, so swash glyphs can be typed into the dialog."""
    import re
    return re.sub(r'\{(?:U\+)?([0-9A-Fa-f]{4,6})\}', lambda m: chr(int(m.group(1), 16)), text)


class _CreatedHandler(adsk.core.CommandCreatedEventHandler):
    def notify(self, args):
        try:
            cmd = args.command
            cmd.okButtonText = 'Make keyring'
            inp = cmd.commandInputs
            d = DEFAULTS
            mm = lambda v: _vi(v / 10.0)

            inp.addTextBoxCommandInput('help', '', '<b>Cloud name keyring</b><br>'
                                       'Type font names exactly as they appear in '
                                       'Fusion\'s Text tool. Any installed font works.', 3, True)
            dd = inp.addDropDownCommandInput('style_mode', 'Lettering',
                                             adsk.core.DropDownStyles.TextListDropDownStyle)
            for opt in MODES:
                dd.listItems.add(opt, opt == d['style_mode'])
            inp.addStringValueInput('name', 'Big word / name', d['name'])
            inp.addStringValueInput('font', 'Big word font', d['font'])
            inp.addBoolValueInput('caps', 'Big word in CAPITALS (duo)', True, '', d['caps'])
            inp.addBoolValueInput('bold', 'Bold', True, '', d['bold'])
            inp.addValueInput('letter_size', 'Letter size', 'mm', mm(d['letter_size']))
            inp.addValueInput('serif_bolden', 'Thicken big word (duo)', 'mm', mm(d['serif_bolden']))

            g = inp.addGroupCommandInput('scriptg', 'Script on top (duo)').children
            g.addStringValueInput('script', 'Script word (blank = same)', d['script'])
            g.addStringValueInput('script_font', 'Script font', d['script_font'])
            g.addBoolValueInput('script_lower', 'Script in lower case', True, '', d['script_lower'])
            g.addFloatSpinnerCommandInput('script_scale', 'Script size (x big word)', '', 0.3, 2, 0.05, d['script_scale'])
            g.addFloatSpinnerCommandInput('script_y', 'Script up / down', '', -1.5, 1.5, 0.05, d['script_y'])
            g.addFloatSpinnerCommandInput('script_angle', 'Script tilt (degrees)', '', -45, 45, 1, d['script_angle'])
            g.addValueInput('script_raise', 'Script stands higher by', 'mm', mm(d['script_raise']))
            g.addValueInput('bolden', 'Thicken script', 'mm', mm(d['bolden']))
            dd = g.addDropDownCommandInput('tail_mode', 'Swash tails',
                                           adsk.core.DropDownStyles.TextListDropDownStyle)
            for opt in TAIL_MODES:
                dd.listItems.add(opt, opt == d['tail_mode'])
            g.addFloatSpinnerCommandInput('tail_length', 'Tail length (x big word)', '', 0, 1, 0.05, d['tail_length'])
            g.addFloatSpinnerCommandInput('tail_height', 'Tail height (0 bottom - 1 top)', '', 0, 1, 0.05, d['tail_height'])
            g.addFloatSpinnerCommandInput('tail_wave', 'Tail waviness', '', 0, 3, 0.1, d['tail_wave'])

            g = inp.addGroupCommandInput('cloud', 'Cloud').children
            g.addValueInput('thickness', 'Thickness', 'mm', mm(d['thickness']))
            g.addFloatSpinnerCommandInput('natural', 'Natural (0 neat - 1 wild)', '', 0, 1, 0.05, d['natural'])
            g.addIntegerSpinnerCommandInput('style', 'Cloud style', 1, 500, 1, d['style'])
            g.addBoolValueInput('flip', 'Flip cloud', True, '', d['flip'])
            g.addFloatSpinnerCommandInput('bump_size', 'Puff size', '', 0.6, 1.5, 0.05, d['bump_size'])
            g.addFloatSpinnerCommandInput('bump_density', 'Puff density', '', 0.6, 1.6, 0.05, d['bump_density'])
            g.addFloatSpinnerCommandInput('padding', 'Space around name', '', 0.6, 2, 0.05, d['padding'])
            g.addValueInput('edge_round', 'Top edge round', 'mm', mm(d['edge_round']))

            g = inp.addGroupCommandInput('inlay', 'Name inlay').children
            g.addValueInput('pocket_depth', 'Pocket depth', 'mm', mm(d['pocket_depth']))
            g.addValueInput('letter_thickness', 'Letter thickness', 'mm', mm(d['letter_thickness']))
            g.addValueInput('clearance', 'Fit gap (per side)', 'mm', mm(d['clearance']))

            g = inp.addGroupCommandInput('hole', 'Keyring hole').children
            dd = g.addDropDownCommandInput('hole_side', 'Hole side',
                                           adsk.core.DropDownStyles.TextListDropDownStyle)
            for opt in ('Left', 'Right', 'None'):
                dd.listItems.add(opt, opt == d['hole_side'])
            g.addValueInput('hole_diameter', 'Hole diameter', 'mm', mm(d['hole_diameter']))
            g.addValueInput('hole_wall', 'Wall around hole', 'mm', mm(d['hole_wall']))

            dd = inp.addDropDownCommandInput('layout', 'Layout',
                                             adsk.core.DropDownStyles.TextListDropDownStyle)
            for opt in LAYOUTS:
                dd.listItems.add(opt, opt == d['layout'])

            on_exec = _ExecuteHandler()
            cmd.execute.add(on_exec)
            _handlers.append(on_exec)
            on_destroy = _DestroyHandler()
            cmd.destroy.add(on_destroy)
            _handlers.append(on_destroy)
        except Exception:
            adsk.core.Application.get().userInterface.messageBox(traceback.format_exc())


class _ExecuteHandler(adsk.core.CommandEventHandler):
    def notify(self, args):
        ui = adsk.core.Application.get().userInterface
        try:
            inp = args.command.commandInputs

            def val(i):
                return inp.itemById(i).value

            p = {
                'style_mode': inp.itemById('style_mode').selectedItem.name,
                'name': val('name').strip() or 'Name',
                'font': val('font').strip(),
                'caps': val('caps'),
                'bold': val('bold'),
                'letter_size': val('letter_size'),
                'serif_bolden': val('serif_bolden'),
                'script': _codes(val('script').strip()),
                'script_font': val('script_font').strip(),
                'script_lower': val('script_lower'),
                'tail_mode': inp.itemById('tail_mode').selectedItem.name,
                'tail_length': val('tail_length'),
                'tail_height': val('tail_height'),
                'tail_wave': val('tail_wave'),
                'script_scale': val('script_scale'),
                'script_y': val('script_y'),
                'script_angle': val('script_angle'),
                'script_raise': val('script_raise'),
                'bolden': val('bolden'),
                'thickness': val('thickness'),
                'natural': val('natural'),
                'style': val('style'),
                'flip': val('flip'),
                'bump_size': val('bump_size'),
                'bump_density': val('bump_density'),
                'padding': val('padding'),
                'edge_round': val('edge_round'),
                'pocket_depth': val('pocket_depth'),
                'letter_thickness': val('letter_thickness'),
                'clearance': val('clearance'),
                'hole_side': inp.itemById('hole_side').selectedItem.name,
                'hole_diameter': val('hole_diameter'),
                'hole_wall': val('hole_wall'),
                'layout': inp.itemById('layout').selectedItem.name,
            }
            if p['letter_thickness'] <= p['pocket_depth']:
                ui.messageBox('Letter thickness must be more than the pocket depth.')
                return
            lay, notes = build(p)
            msg = 'Done: %d top puffs.\n\nTo print: File > Export > 3MF (or right-click each body > ' \
                  'Save as Mesh), then open in Bambu Studio.' % lay['n_top']
            if notes:
                msg += '\n\nNotes:\n- ' + '\n- '.join(notes)
            ui.messageBox(msg, 'Cloud name keyring')
        except Exception:
            ui.messageBox('Something went wrong:\n' + traceback.format_exc())


class _DestroyHandler(adsk.core.CommandEventHandler):
    def notify(self, args):
        adsk.terminate()


def run(context):
    ui = None
    try:
        app = adsk.core.Application.get()
        ui = app.userInterface
        # every keyring goes into its own new design
        app.documents.add(adsk.core.DocumentTypes.FusionDesignDocumentType)
        cmd_def = ui.commandDefinitions.itemById(CMD_ID)
        if cmd_def:
            cmd_def.deleteMe()
        cmd_def = ui.commandDefinitions.addButtonDefinition(
            CMD_ID, 'Cloud Name Keyring', 'Make a cloud-shaped name keyring')
        on_created = _CreatedHandler()
        cmd_def.commandCreated.add(on_created)
        _handlers.append(on_created)
        cmd_def.execute()
        adsk.autoTerminate(False)
    except Exception:
        if ui:
            ui.messageBox('Failed:\n' + traceback.format_exc())


def stop(context):
    try:
        ui = adsk.core.Application.get().userInterface
        cmd_def = ui.commandDefinitions.itemById(CMD_ID)
        if cmd_def:
            cmd_def.deleteMe()
    except Exception:
        pass
