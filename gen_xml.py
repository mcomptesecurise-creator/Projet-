"""Mini-bibliothèque d'émission XML pour fichiers .rbxlx (format place Roblox Studio)."""
import math

_ref_counter = 0

def next_ref():
    global _ref_counter
    _ref_counter += 1
    return "RBX%016X" % _ref_counter


def esc(s):
    return (s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
             .replace('"', "&quot;"))


# ---------- CFrame minimal (pos + matrice 3x3) ----------
def rot_matrix(yaw=0.0, pitch=0.0, roll=0.0):
    cy, sy = math.cos(yaw), math.sin(yaw)
    cp, sp = math.cos(pitch), math.sin(pitch)
    cr, sr = math.cos(roll), math.sin(roll)
    # R = Ry * Rx * Rz
    Ry = [[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]
    Rx = [[1, 0, 0], [0, cp, -sp], [0, sp, cp]]
    Rz = [[cr, -sr, 0], [sr, cr, 0], [0, 0, 1]]

    def mul(A, B):
        return [[sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)] for i in range(3)]

    return mul(mul(Ry, Rx), Rz)


def cf(pos=(0.0, 0.0, 0.0), yaw=0.0, pitch=0.0, roll=0.0):
    return (tuple(pos), rot_matrix(yaw, pitch, roll))


def cf_mul(a, b):
    (pa, Ra), (pb, Rb) = a, b
    p = tuple(pa[i] + sum(Ra[i][k] * pb[k] for k in range(3)) for i in range(3))
    R = [[sum(Ra[i][k] * Rb[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
    return (p, R)


def cf_inv(a):
    (p, R) = a
    Rt = [[R[j][i] for j in range(3)] for i in range(3)]
    pinv = tuple(-sum(Rt[i][k] * p[k] for k in range(3)) for i in range(3))
    return (pinv, Rt)


def cf_str(c):
    (p, R) = c
    vals = [p[0], p[1], p[2]] + [R[i][j] for i in range(3) for j in range(3)]
    return "".join("<%s>%.6f</%s>" % (TAGS_CF[i], vals[i], TAGS_CF[i]) for i in range(12))


TAGS_CF = ["X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]

IDENTITY = cf()


def fmt(v):
    return ("%.6f" % v).rstrip("0").rstrip(".") or "0"


class Item:
    def __init__(self, cls, name):
        self.cls = cls
        self.name = name
        self.props = []  # list of raw XML strings (without indent)
        self.children = []
        self.ref = next_ref()

    def prop(self, xml):
        self.props.append(xml)

    def add(self, child):
        self.children.append(child)
        return child

    # helpers de propriétés courantes
    def p_string(self, name, val):
        self.prop('<string name="%s">%s</string>' % (name, esc(val)))

    def p_int(self, name, val):
        self.prop('<int name="%s">%d</int>' % (name, int(val)))

    def p_float(self, name, val):
        self.prop('<float name="%s">%s</float>' % (name, fmt(float(val))))

    def p_bool(self, name, val):
        self.prop('<bool name="%s">%s</bool>' % (name, "true" if val else "false"))

    def p_vector3(self, name, v):
        self.prop('<Vector3 name="%s"><X>%s</X><Y>%s</Y><Z>%s</Z></Vector3>'
                  % (name, fmt(v[0]), fmt(v[1]), fmt(v[2])))

    def p_color3(self, name, rgb):  # rgb en 0-255
        self.prop('<Color3 name="%s"><R>%s</R><G>%s</G><B>%s</B></Color3>'
                  % (name, fmt(rgb[0] / 255.0), fmt(rgb[1] / 255.0), fmt(rgb[2] / 255.0)))

    def p_cframe(self, name, c):
        self.prop('<CFrame name="%s">%s</CFrame>' % (name, cf_str(c)))

    def p_ref(self, name, item):
        self.prop('<Ref name="%s">%s</Ref>' % (name, item.ref))

    def p_source(self, src):
        assert "]]>" not in src, "CDATA conflict in script source"
        self.prop('<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>' % src)

    def emit(self, indent=0):
        pad = "\t" * indent
        lines = ['%s<Item class="%s" referent="%s">' % (pad, self.cls, self.ref)]
        lines.append('%s\t<Properties>' % pad)
        lines.append('%s\t\t<string name="Name">%s</string>' % (pad, esc(self.name)))
        for p in self.props:
            lines.append("%s\t\t%s" % (pad, p))
        lines.append('%s\t</Properties>' % pad)
        for ch in self.children:
            lines.extend(ch.emit(indent + 1))
        lines.append('%s</Item>' % pad)
        return lines


def color(r, g, b):
    return (r, g, b)


# ---------- fabriques de parts ----------
SHAPE_BLOCK = 0
SHAPE_BALL = 1
SHAPE_CYLINDER = 2
SHAPE_WEDGE = 3


def part(parent, name, c, size, col, shape=SHAPE_BLOCK, anchored=True,
         transparency=0.0, cancollide=True):
    it = Item("Part", name)
    it.p_cframe("CFrame", c)
    it.p_vector3("Size", size)
    it.p_color3("Color", col)
    it.p_int("Shape", shape)
    it.p_bool("Anchored", anchored)
    it.p_float("Transparency", transparency)
    it.p_bool("CanCollide", cancollide)
    parent.add(it)
    return it


def box(parent, name, pos, size, col, yaw=0.0, **kw):
    return part(parent, name, cf(pos, yaw=yaw), size, col, SHAPE_BLOCK, **kw)


def ball(parent, name, pos, radius, col, **kw):
    return part(parent, name, cf(pos), (radius * 2,) * 3, col, SHAPE_BALL, **kw)


def cyl(parent, name, pos, radius, height, col, yaw=0.0, pitch=0.0, **kw):
    # cylindre vertical par défaut; pitch=pi/2 -> horizontal le long de X
    return part(parent, name, cf(pos, yaw=yaw, pitch=pitch), (radius * 2, height, radius * 2), col, SHAPE_CYLINDER, **kw)


def wedge(parent, name, pos, size, col, yaw=0.0, **kw):
    return part(parent, name, cf(pos, yaw=yaw), size, col, SHAPE_WEDGE, **kw)


def pointlight(parent, name, pos, col, brightness=1.0, rng=20.0, enabled=True):
    it = Item("PointLight", name)
    it.p_color3("Color", col)
    it.p_float("Brightness", brightness)
    it.p_float("Range", rng)
    it.p_bool("Enabled", enabled)
    it.p_cframe("CFrame", cf(pos))
    parent.add(it)
    return it


def stringvalue(parent, name, value):
    it = Item("StringValue", name)
    it.p_string("Value", value)
    parent.add(it)
    return it


def proximityprompt(parent, objecttext, actiontext, maxdist=10.0):
    it = Item("ProximityPrompt", "InteractPrompt")
    it.p_string("ObjectText", objecttext)
    it.p_string("ActionText", actiontext)
    it.p_float("MaxActivationDistance", maxdist)
    it.p_bool("Enabled", True)
    it.p_float("HoldDuration", 0.0)
    parent.add(it)
    return it


def folder(parent, name):
    it = Item("Folder", name)
    parent.add(it)
    return it


def model(parent, name):
    it = Item("Model", name)
    parent.add(it)
    return it


def script_item(parent, name, src, cls="Script"):
    it = Item(cls, name)
    it.p_source(src)
    parent.add(it)
    return it


def remote_event(parent, name):
    it = Item("RemoteEvent", name)
    parent.add(it)
    return it


def remote_function(parent, name):
    it = Item("RemoteFunction", name)
    parent.add(it)
    return it


def weld(parent, part0, part1, c0, c1=None):
    it = Item("Weld", "Weld")
    it.p_ref("Part0", part0)
    it.p_ref("Part1", part1)
    it.p_cframe("C0", c0)
    it.p_cframe("C1", c1 or IDENTITY)
    parent.add(it)
    return it


def header():
    return [
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">',
    ]


def footer():
    return ["</roblox>"]
