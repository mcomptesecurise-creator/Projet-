"""Construction procédurale de la map complète et des 12 modèles d'animaux."""
import math
import random
from gen_xml import (Item, part, box, ball, cyl, wedge, pointlight, stringvalue,
                     proximityprompt, folder, model, weld, cf, cf_mul, cf_inv,
                     IDENTITY, SHAPE_BLOCK, SHAPE_BALL, SHAPE_CYLINDER, SHAPE_WEDGE)

# ---------- palette ----------
GRASS = (86, 170, 80)
GRASS_DARK = (70, 150, 70)
PATH = (214, 192, 130)
WOOD = (120, 85, 50)
LEAF = (60, 160, 70)
LEAF_DARK = (40, 120, 55)
WHITE = (240, 240, 240)
ORANGE = (245, 140, 40)
TURQ = (60, 210, 210)
YELLOW = (250, 220, 60)
PURPLE = (150, 80, 210)
BLUE = (60, 120, 255)
RED = (220, 50, 50)
METAL = (110, 115, 125)
DARK = (40, 40, 55)
STONE = (150, 150, 160)
WATER = (80, 160, 255)
GOLD = (255, 205, 40)


def welded_model(parent, name, root_cf, parts, species=None, root_size=(0.6, 0.6, 0.6)):
    m = model(parent, name)
    root = part(m, "HumanoidRootPart", root_cf, root_size, WHITE,
                anchored=True, transparency=1.0, cancollide=True)
    m.p_ref("PrimaryPart", root)
    m.root = root
    if species:
        stringvalue(m, "Species", species)
    for spec in parts:
        pname, c, size, col, shape, opts = spec
        p = part(m, pname, c, size, col, shape, anchored=True,
                 cancollide=opts.get("cancollide", False),
                 transparency=opts.get("transparency", 0.0))
        weld(m, root, p, cf_mul(cf_inv(root_cf), c))
    return m


# =====================================================================
#  ANIMAUX (12 modèles procéduraux, silhouettes distinctes)
# =====================================================================
def P(name, pos, size, col, shape=SHAPE_BLOCK, **opts):
    return (name, cf(pos, **opts.pop("rot", {}) if "rot" in opts else {}), size, col, shape, opts)


def B(name, pos, r, col, **opts):
    return P(name, pos, (r * 2,) * 3, col, SHAPE_BALL, **opts)


def C(name, pos, r, h, col, **opts):
    return P(name, pos, (r * 2, h, r * 2), col, SHAPE_CYLINDER, **opts)


def W(name, pos, size, col, **opts):
    return P(name, pos, size, col, SHAPE_WEDGE, **opts)


def eyes(parts, y, z, spread, r=0.3, pupil_r=0.14, eye_col=(255, 255, 255)):
    parts.append(B("EyeL", (spread, y, z), r, eye_col))
    parts.append(B("EyeR", (-spread, y, z), r, eye_col))
    parts.append(B("PupilL", (spread, y, z + r * 0.75), pupil_r, (20, 20, 20)))
    parts.append(B("PupilR", (-spread, y, z + r * 0.75), pupil_r, (20, 20, 20)))


def build_animals(animals_folder):
    # 1. BLOBCAT — chat gélatineux turquoise rebondissant
    welded_model(animals_folder, "Blobcat", cf((0, 1.1, 0)), [
        B("Body", (0, 1.1, 0), 1.1, TURQ),
        B("Belly", (0, 0.95, 0.65), 0.7, (140, 235, 235)),
        B("AnimEarL", (0.55, 2.05, 0), 0.32, (40, 170, 175)),
        B("AnimEarR", (-0.55, 2.05, 0), 0.32, (40, 170, 175)),
        B("AnimTail", (0, 0.9, -1.15), 0.3, (40, 170, 175)),
        B("FootL", (0.5, 0.28, 0.55), 0.28, (40, 170, 175)),
        B("FootR", (-0.5, 0.28, 0.55), 0.28, (40, 170, 175)),
    ] + (lambda p: (eyes(p, 1.45, 0.85, 0.42), p)[1])([]), species="Blobcat")

    # 2. CHOMPANDA — panda rond, mâchoire animée
    parts = [
        B("Body", (0, 1.3, 0), 1.3, (245, 245, 245)),
        B("EarL", (0.7, 2.4, 0), 0.35, (30, 30, 30)),
        B("EarR", (-0.7, 2.4, 0), 0.35, (30, 30, 30)),
        B("PatchL", (0.45, 1.6, 1.05), 0.32, (30, 30, 30)),
        B("PatchR", (-0.45, 1.6, 1.05), 0.32, (30, 30, 30)),
        P("AnimJaw", (0, 0.95, 0.95), (0.5, 0.25, 0.4), (245, 245, 245)),
        B("ArmL", (1.15, 1.1, 0.2), 0.35, (30, 30, 30)),
        B("ArmR", (-1.15, 1.1, 0.2), 0.35, (30, 30, 30)),
        B("FootL", (0.6, 0.35, 0.6), 0.4, (30, 30, 30)),
        B("FootR", (-0.6, 0.35, 0.6), 0.4, (30, 30, 30)),
    ]
    eyes(parts, 1.62, 1.28, 0.45, r=0.18, pupil_r=0.09)
    welded_model(animals_folder, "Chompanda", cf((0, 1.3, 0)), parts, species="Chompanda")

    # 3. CROCOBOOM — crocodile explosif
    parts = [
        P("Body", (0, 1.0, -0.3), (2.6, 1.1, 1.1), (70, 160, 60)),
        P("Snout", (0, 1.15, 1.6), (1.3, 0.7, 0.9), (50, 130, 45)),
        P("AnimJaw", (0, 0.7, 1.55), (1.2, 0.35, 0.85), (50, 130, 45)),
        P("Tooth1", (0.35, 1.52, 2.15), (0.18, 0.25, 0.18), WHITE),
        P("Tooth2", (0.12, 1.52, 2.18), (0.18, 0.25, 0.18), WHITE),
        P("Tooth3", (-0.12, 1.52, 2.18), (0.18, 0.25, 0.18), WHITE),
        P("Tooth4", (-0.35, 1.52, 2.15), (0.18, 0.25, 0.18), WHITE),
        W("Spike1", (0, 1.8, -0.6), (0.45, 0.55, 0.45), ORANGE, rot={"yaw": math.pi}),
        W("Spike2", (0, 1.8, -1.2), (0.45, 0.55, 0.45), ORANGE, rot={"yaw": math.pi}),
        W("Spike3", (0, 1.8, -1.8), (0.45, 0.55, 0.45), ORANGE, rot={"yaw": math.pi}),
        P("Tail1", (0, 0.9, -2.0), (1.0, 0.7, 0.7), (70, 160, 60)),
        P("AnimTail", (0, 0.85, -2.8), (0.6, 0.6, 0.6), (50, 130, 45)),
        P("LegFL", (0.5, 0.4, 0.9), (0.35, 0.8, 0.35), (50, 130, 45)),
        P("LegFR", (-0.5, 0.4, 0.9), (0.35, 0.8, 0.35), (50, 130, 45)),
        P("LegBL", (0.5, 0.4, -1.2), (0.35, 0.8, 0.35), (50, 130, 45)),
        P("LegBR", (-0.5, 0.4, -1.2), (0.35, 0.8, 0.35), (50, 130, 45)),
    ]
    eyes(parts, 1.55, 1.15, 0.4, r=0.22, pupil_r=0.1, eye_col=(255, 230, 80))
    welded_model(animals_folder, "Crocoboom", cf((0, 1.0, 0)), parts, species="Crocoboom")

    # 4. FLUFFZILLA — géant poilu
    parts = [
        B("Body", (0, 2.3, 0), 2.2, (150, 130, 115)),
        B("Belly", (0, 2.0, 1.3), 1.4, (200, 185, 170)),
        B("AnimEarL", (0.8, 4.1, 0.3), 0.3, (120, 105, 90)),
        B("AnimEarR", (-0.8, 4.1, 0.3), 0.3, (120, 105, 90)),
        B("Fur1", (0, 4.4, -0.6), 0.4, (150, 130, 115)),
        B("Fur2", (0.5, 4.35, -0.2), 0.4, (150, 130, 115)),
        B("Fur3", (-0.5, 4.35, -0.2), 0.4, (150, 130, 115)),
        B("ArmL", (2.0, 1.8, 0.5), 0.7, (140, 122, 105)),
        B("ArmR", (-2.0, 1.8, 0.5), 0.7, (140, 122, 105)),
        B("FootL", (0.9, 0.6, 1.0), 0.7, (120, 105, 90)),
        B("FootR", (-0.9, 0.6, 1.0), 0.7, (120, 105, 90)),
        B("AnimTail", (0, 1.5, -2.2), 0.5, (140, 122, 105)),
    ]
    eyes(parts, 2.9, 1.9, 0.6, r=0.35, pupil_r=0.16)
    welded_model(animals_folder, "Fluffzilla", cf((0, 2.3, 0)), parts, species="Fluffzilla")

    # 5. TOXIC BUNNY — lapin mutant
    parts = [
        B("Body", (0, 1.0, 0), 1.0, (150, 90, 200)),
        B("Belly", (0, 0.85, 0.6), 0.6, (90, 220, 80)),
        P("AnimEarL", (0.35, 2.35, 0), (0.35, 1.7, 0.35), (120, 60, 170), rot={"roll": -0.15}),
        P("AnimEarR", (-0.35, 2.35, 0), (0.35, 1.7, 0.35), (120, 60, 170), rot={"roll": 0.15}),
        B("AnimTail", (0, 0.9, -1.05), 0.3, WHITE),
        B("FootL", (0.45, 0.3, 0.55), 0.3, (120, 60, 170)),
        B("FootR", (-0.45, 0.3, 0.55), 0.3, (120, 60, 170)),
    ]
    eyes(parts, 1.35, 0.85, 0.38, r=0.28, pupil_r=0.12, eye_col=(120, 255, 60))
    welded_model(animals_folder, "ToxicBunny", cf((0, 1.0, 0)), parts, species="ToxicBunny")

    # 6. SHARKDOG — requin/chien
    parts = [
        P("Body", (0, 1.0, -0.2), (2.4, 1.0, 1.0), (100, 140, 180)),
        P("Snout", (0, 1.1, 1.5), (1.0, 0.8, 0.8), (85, 120, 160)),
        B("Nose", (0, 1.15, 1.95), 0.2, (20, 20, 20)),
        W("DorsalFin", (0, 1.8, -0.3), (0.9, 0.9, 0.3), (85, 120, 160)),
        W("AnimTail", (0, 1.1, -1.8), (0.8, 0.9, 0.25), (85, 120, 160), rot={"yaw": math.pi}),
        P("LegFL", (0.45, 0.45, 0.8), (0.3, 0.9, 0.3), (85, 120, 160)),
        P("LegFR", (-0.45, 0.45, 0.8), (0.3, 0.9, 0.3), (85, 120, 160)),
        P("LegBL", (0.45, 0.45, -1.0), (0.3, 0.9, 0.3), (85, 120, 160)),
        P("LegBR", (-0.45, 0.45, -1.0), (0.3, 0.9, 0.3), (85, 120, 160)),
        P("AnimEarL", (0.45, 1.6, 1.2), (0.25, 0.6, 0.25), (70, 100, 135), rot={"roll": 0.4}),
        P("AnimEarR", (-0.45, 1.6, 1.2), (0.25, 0.6, 0.25), (70, 100, 135), rot={"roll": -0.4}),
    ]
    eyes(parts, 1.35, 1.75, 0.35, r=0.22, pupil_r=0.1)
    welded_model(animals_folder, "Sharkdog", cf((0, 1.0, 0)), parts, species="Sharkdog")

    # 7. BANANA GORILLA
    parts = [
        P("Body", (0, 1.9, 0), (1.9, 2.0, 1.4), (110, 75, 40)),
        P("Chest", (0, 2.2, 0.85), (1.2, 1.2, 0.5), (250, 220, 60)),
        B("Head", (0, 3.3, 0.4), 0.95, (110, 75, 40)),
        B("Face", (0, 3.2, 1.0), 0.6, (250, 220, 60)),
        P("ArmL", (1.15, 1.3, 0), (0.5, 1.8, 0.5), (100, 65, 35)),
        P("ArmR", (-1.15, 1.3, 0), (0.5, 1.8, 0.5), (100, 65, 35)),
        P("LegL", (0.6, 0.5, 0), (0.6, 1.0, 0.6), (100, 65, 35)),
        P("LegR", (-0.6, 0.5, 0), (0.6, 1.0, 0.6), (100, 65, 35)),
        C("Banana", (0.55, 4.15, 0.3), 0.16, 0.9, (250, 230, 80), rot={"pitch": 0.6, "yaw": 0.4}),
    ]
    eyes(parts, 3.4, 1.25, 0.3, r=0.2, pupil_r=0.09)
    welded_model(animals_folder, "BananaGorilla", cf((0, 1.9, 0)), parts, species="BananaGorilla")

    # 8. NIGHTMARE DUCK — canard inquiétant
    parts = [
        B("Body", (0, 0.9, 0), 1.0, (60, 40, 90)),
        B("Head", (0, 1.7, 0.6), 0.65, (70, 50, 105)),
        W("Beak", (0, 1.6, 1.25), (0.5, 0.3, 0.5), ORANGE),
        P("WingL", (1.0, 1.0, -0.1), (0.2, 0.6, 0.9), (50, 33, 78)),
        P("WingR", (-1.0, 1.0, -0.1), (0.2, 0.6, 0.9), (50, 33, 78)),
        P("FootL", (0.4, 0.1, 0.4), (0.3, 0.2, 0.5), ORANGE),
        P("FootR", (-0.4, 0.1, 0.4), (0.3, 0.2, 0.5), ORANGE),
    ]
    eyes(parts, 1.85, 1.1, 0.28, r=0.26, pupil_r=0.1, eye_col=(220, 180, 255))
    welded_model(animals_folder, "NightmareDuck", cf((0, 0.9, 0)), parts, species="NightmareDuck")

    # 9. PUDDING TURTLE — tortue gélatineuse
    parts = [
        B("Body", (0, 0.55, 0), 0.7, (250, 220, 180)),
        B("Shell", (0, 0.8, -0.15), 0.8, (255, 160, 90)),
        B("ShellDot1", (0.3, 1.25, -0.3), 0.15, (255, 90, 160)),
        B("ShellDot2", (-0.3, 1.25, -0.3), 0.15, (255, 90, 160)),
        B("ShellDot3", (0, 1.4, 0.1), 0.15, (255, 90, 160)),
        B("Head", (0, 0.6, 0.8), 0.4, (250, 220, 180)),
        B("FootFL", (0.4, 0.2, 0.4), 0.2, (230, 195, 150)),
        B("FootFR", (-0.4, 0.2, 0.4), 0.2, (230, 195, 150)),
        B("FootBL", (0.4, 0.2, -0.4), 0.2, (230, 195, 150)),
        B("FootBR", (-0.4, 0.2, -0.4), 0.2, (230, 195, 150)),
    ]
    eyes(parts, 0.7, 1.1, 0.15, r=0.12, pupil_r=0.06)
    welded_model(animals_folder, "PuddingTurtle", cf((0, 0.55, 0)), parts, species="PuddingTurtle")

    # 10. LAVA PUG — chien volcanique
    parts = [
        B("Body", (0, 0.7, 0), 0.75, (230, 200, 160)),
        B("Head", (0, 0.95, 0.65), 0.55, (230, 200, 160)),
        P("Snout", (0, 0.85, 1.15), (0.35, 0.3, 0.3), (200, 160, 120)),
        B("Nose", (0, 0.9, 1.3), 0.1, (20, 20, 20)),
        P("AnimEarL", (0.35, 1.4, 0.5), (0.2, 0.35, 0.2), (120, 90, 70), rot={"roll": 0.5}),
        P("AnimEarR", (-0.35, 1.4, 0.5), (0.2, 0.35, 0.2), (120, 90, 70), rot={"roll": -0.5}),
        P("LavaCrack1", (0.3, 0.9, 0.3), (0.08, 0.5, 0.08), (255, 80, 20), rot={"yaw": 0.5}),
        P("LavaCrack2", (-0.3, 0.85, 0.2), (0.08, 0.45, 0.08), (255, 80, 20), rot={"yaw": -0.4}),
        P("LavaCrack3", (0, 1.05, -0.3), (0.08, 0.4, 0.08), (255, 80, 20)),
        B("AnimTail", (0, 0.8, -0.8), 0.2, (200, 160, 120)),
    ]
    eyes(parts, 1.05, 1.05, 0.22, r=0.16, pupil_r=0.08, eye_col=(255, 120, 40))
    welded_model(animals_folder, "LavaPug", cf((0, 0.7, 0)), parts, species="LavaPug")

    # 11. SPACE CHICKEN — poulet extraterrestre
    parts = [
        B("Body", (0, 0.8, 0), 0.85, (245, 245, 250)),
        B("Head", (0, 1.55, 0.45), 0.5, (245, 245, 250)),
        P("Comb1", (0.15, 1.95, 0.4), (0.12, 0.3, 0.2), RED),
        P("Comb2", (0, 2.02, 0.4), (0.12, 0.32, 0.2), RED),
        P("Comb3", (-0.15, 1.95, 0.4), (0.12, 0.3, 0.2), RED),
        W("Beak", (0, 1.5, 0.95), (0.4, 0.25, 0.4), ORANGE),
        P("WingL", (0.8, 0.9, 0), (0.15, 0.5, 0.7), (230, 230, 240)),
        P("WingR", (-0.8, 0.9, 0), (0.15, 0.5, 0.7), (230, 230, 240)),
        C("Antenna", (0, 2.2, 0.4), 0.04, 0.6, METAL),
        B("Star", (0, 2.55, 0.4), 0.15, (255, 240, 120)),
        P("FootL", (0.25, 0.1, 0.3), (0.15, 0.2, 0.35), ORANGE),
        P("FootR", (-0.25, 0.1, 0.3), (0.15, 0.2, 0.35), ORANGE),
    ]
    eyes(parts, 1.65, 0.85, 0.2, r=0.2, pupil_r=0.09, eye_col=(120, 220, 255))
    welded_model(animals_folder, "SpaceChicken", cf((0, 0.8, 0)), parts, species="SpaceChicken")

    # 12. KING SLIME — slime royal couronné
    parts = [
        B("Body", (0, 1.7, 0), 1.7, (150, 60, 220), transparency=0.35),
        B("Core", (0, 1.6, 0.3), 0.9, (220, 140, 255), transparency=0.2),
        P("CrownBand", (0, 3.5, 0), (1.1, 0.25, 1.1), GOLD),
        C("CrownSpike1", (0.4, 3.85, 0), 0.09, 0.45, GOLD),
        C("CrownSpike2", (0, 3.9, 0), 0.09, 0.55, GOLD),
        C("CrownSpike3", (-0.4, 3.85, 0), 0.09, 0.45, GOLD),
        P("Mouth", (0, 1.4, 1.55), (0.5, 0.15, 0.1), (60, 20, 90)),
        B("FootL", (0.7, 0.3, 0.6), 0.4, (130, 50, 190)),
        B("FootR", (-0.7, 0.3, 0.6), 0.4, (130, 50, 190)),
    ]
    eyes(parts, 2.1, 1.35, 0.55, r=0.35, pupil_r=0.15)
    welded_model(animals_folder, "KingSlime", cf((0, 1.7, 0)), parts, species="KingSlime")


def build_accessories(acc_folder):
    welded_model(acc_folder, "Crown", cf((0, 0, 0)), [
        P("Band", (0, 0, 0), (0.9, 0.25, 0.9), GOLD),
        C("Spike1", (0.3, 0.3, 0), 0.09, 0.4, GOLD),
        C("Spike2", (0, 0.35, 0), 0.09, 0.5, GOLD),
        C("Spike3", (-0.3, 0.3, 0), 0.09, 0.4, GOLD),
    ], root_size=(0.5, 0.2, 0.5))
    welded_model(acc_folder, "Halo", cf((0, 0, 0)), [
        C("Ring", (0, 0, 0), 0.6, 0.12, GOLD),
    ], root_size=(0.3, 0.1, 0.3))
    welded_model(acc_folder, "Horns", cf((0, 0, 0)), [
        W("HornL", (0.3, 0.2, 0), (0.3, 0.5, 0.3), WHITE, rot={"roll": 0.5}),
        W("HornR", (-0.3, 0.2, 0), (0.3, 0.5, 0.3), WHITE, rot={"roll": -0.5}),
    ], root_size=(0.3, 0.2, 0.3))


# =====================================================================
#  DÉCOS RÉUTILISABLES
# =====================================================================
def tree(parent, x, z, s=1.0, col=LEAF):
    cyl(parent, "Trunk", (x, 1.5 * s, z), 0.35 * s, 3 * s, WOOD)
    ball(parent, "Leaves1", (x, 3.4 * s, z), 1.6 * s, col)
    ball(parent, "Leaves2", (x + 0.9 * s, 2.8 * s, z + 0.4 * s), 1.1 * s, col)
    ball(parent, "Leaves3", (x - 0.8 * s, 2.9 * s, z - 0.5 * s), 1.0 * s, col)


def flower(parent, x, z, col=None):
    col = col or (random.randint(150, 255), random.randint(80, 200), random.randint(80, 200))
    cyl(parent, "Stem", (x, 0.25, z), 0.05, 0.5, (60, 140, 60))
    ball(parent, "Petal", (x, 0.55, z), 0.18, col)


def rock(parent, x, z, s=1.0):
    ball(parent, "Rock", (x, 0.4 * s, z), 0.6 * s, STONE)


def bush(parent, x, z, col=LEAF_DARK):
    ball(parent, "Bush", (x, 0.5, z), 0.8, col)


def bench(parent, x, z, yaw=0.0):
    box(parent, "Seat", (x, 0.55, z), (3, 0.25, 1), WOOD, yaw=yaw)
    box(parent, "Back", (x, 1.1, z), (3, 0.9, 0.2), WOOD, yaw=yaw)
    box(parent, "Leg1", (x, 0.25, z), (0.2, 0.5, 0.8), WOOD, yaw=yaw)
    box(parent, "Leg2", (x, 0.25, z), (0.2, 0.5, 0.8), WOOD, yaw=yaw)


def lamp(parent, x, z):
    cyl(parent, "Pole", (x, 2.75, z), 0.15, 5.5, DARK)
    ball(parent, "Bulb", (x, 5.6, z), 0.45, (255, 240, 180))
    pointlight(parent, "LampLight", (x, 5.6, z), (255, 230, 170), brightness=1.2, rng=28)


def sign(parent, name, pos, size, text, color_hex="FFFFFF", col=DARK):
    p = box(parent, name, pos, size, col)
    stringvalue(p, "SignText", text)
    stringvalue(p, "SignColor", color_hex)
    return p


def path(parent, x1, z1, x2, z2, width=8):
    dx, dz = x2 - x1, z2 - z1
    length = math.hypot(dx, dz)
    yaw = math.atan2(dx, dz)
    box(parent, "Path", ((x1 + x2) / 2, 0.02, (z1 + z2) / 2), (width, 0.04, length), PATH, yaw=yaw)


# =====================================================================
#  ENCLOS
# =====================================================================
ENCLOSURES = [
    # id, cx, cz, name, ground color, fence color, decor
    ("meadow", 75, 80, "🌼 MEADOW PEN", (110, 190, 100), (245, 240, 220), "meadow"),
    ("bamboo", -75, 80, "🎋 BAMBOO PEN", (90, 175, 95), (240, 210, 90), "bamboo"),
    ("jungle", 80, -80, "🌴 JUNGLE PEN", (60, 140, 70), (110, 80, 45), "jungle"),
    ("pond", -80, -80, "🌙 NIGHT POND", (70, 90, 120), (80, 80, 110), "pond"),
    ("swamp", 145, 0, "🐊 SWAMP PEN", (95, 130, 80), (90, 110, 70), "swamp"),
    ("hills", -145, 0, "⛰️ HILLS PEN", (120, 170, 90), (150, 120, 90), "hills"),
    ("wasteland", 0, -145, "☣️ TOXIC WASTELAND", (120, 110, 90), (90, 90, 100), "wasteland"),
    ("pool", 60, 145, "🏖️ POOL PEN", (230, 215, 150), (240, 240, 245), "pool"),
    ("danger", -150, 140, "⚠ DANGER ZONE", (70, 70, 85), METAL, "danger"),
    ("secret", 170, -150, "❓ SECRET ZONE", (90, 70, 130), (60, 50, 80), "secret"),
]


def decor(parent, kind, cx, cz, w, d):
    rnd = random.Random(hash(kind) & 0xFFFF)
    if kind == "meadow":
        for i in range(6):
            flower(parent, cx + rnd.uniform(-w / 2 + 4, w / 2 - 4), cz + rnd.uniform(-d / 2 + 4, d / 2 - 4))
        bush(parent, cx - w / 4, cz - d / 4)
        bush(parent, cx + w / 4, cz + d / 4, LEAF)
        tree(parent, cx - w / 2 + 6, cz + d / 2 - 6, 1.2)
    elif kind == "bamboo":
        for i in range(8):
            x = cx + rnd.uniform(-w / 2 + 3, w / 2 - 3)
            z = cz + rnd.uniform(-d / 2 + 3, d / 2 - 3)
            cyl(parent, "Bamboo", (x, 2.5, z), 0.18, 5, (140, 200, 90))
        tree(parent, cx + w / 4, cz - d / 4, 1.0)
    elif kind == "jungle":
        for i in range(5):
            tree(parent, cx + rnd.uniform(-w / 2 + 5, w / 2 - 5), cz + rnd.uniform(-d / 2 + 5, d / 2 - 5), rnd.uniform(0.9, 1.5), LEAF_DARK)
        for i in range(4):
            x = cx + rnd.uniform(-w / 2 + 4, w / 2 - 4)
            cyl(parent, "Vine", (x, 2.5, cz + rnd.uniform(-d / 2 + 4, d / 2 - 4)), 0.07, 5, (70, 150, 60))
    elif kind == "pond":
        box(parent, "Water", (cx, 0.12, cz), (w * 0.6, 0.1, d * 0.6), (60, 80, 140), transparency=0.35, cancollide=False)
        for i in range(5):
            cyl(parent, "Lily", (cx + rnd.uniform(-w / 4, w / 4), 0.18, cz + rnd.uniform(-d / 4, d / 4)), 0.5, 0.06, (70, 160, 70))
        tree(parent, cx - w / 3, cz - d / 3, 1.1, (80, 70, 110))
        sign(parent, "SignPond", (cx + w / 2 - 4, 1.5, cz - d / 2 + 4), (4, 1.2, 0.3), "🌙 spooky...", "C080FF")
    elif kind == "swamp":
        box(parent, "Water", (cx - w * 0.2, 0.12, cz + d * 0.15), (w * 0.5, 0.1, d * 0.45), WATER, transparency=0.4, cancollide=False)
        for i in range(6):
            cyl(parent, "Reed", (cx + rnd.uniform(-w / 2 + 4, w / 2 - 4), 1.0, cz + rnd.uniform(-d / 2 + 4, d / 2 - 4)), 0.09, 2, (90, 140, 70))
        rock(parent, cx + w / 4, cz - d / 4)
        rock(parent, cx - w / 3, cz + d / 4, 0.7)
    elif kind == "hills":
        for i in range(4):
            ball(parent, "Mound", (cx + rnd.uniform(-w / 3, w / 3), 0.5, cz + rnd.uniform(-d / 3, d / 3)), rnd.uniform(0.9, 1.5), (110, 150, 90))
        rock(parent, cx + w / 4, cz + d / 4, 1.3)
        rock(parent, cx - w / 4, cz - d / 4, 0.9)
        tree(parent, cx, cz + d / 2 - 6, 1.2)
    elif kind == "wasteland":
        for i in range(5):
            wedge(parent, "Crystal", (cx + rnd.uniform(-w / 2 + 4, w / 2 - 4), 0.6, cz + rnd.uniform(-d / 2 + 4, d / 2 - 4)),
                  (0.7, 1.2, 0.7), (120, 220, 90))
        cyl(parent, "DeadTrunk", (cx - w / 4, 1.5, cz - d / 4), 0.25, 3, (70, 60, 70))
        sign(parent, "SignWaste", (cx + w / 2 - 4, 1.6, cz - d / 2 + 4), (4, 1.2, 0.3), "☣️ TOXIC!", "7CFC60")
    elif kind == "pool":
        box(parent, "Water", (cx, 0.12, cz), (w * 0.55, 0.1, d * 0.55), WATER, transparency=0.35, cancollide=False)
        cyl(parent, "PalmTrunk", (cx - w / 3, 2.5, cz - d / 3), 0.25, 5, WOOD, pitch=0.2)
        for i in range(5):
            wedge(parent, "PalmLeaf", (cx - w / 3 + 0.5, 5.2, cz - d / 3), (2.2, 0.2, 0.6), LEAF, yaw=i * 1.26)
        for i in range(4):
            flower(parent, cx + rnd.uniform(-w / 4, w / 4), cz + d / 3 + rnd.uniform(-3, 3), (255, 200, 80))
    elif kind == "danger":
        box(parent, "HazardStripe1", (cx - w / 4, 0.14, cz), (w / 2, 0.06, 2), YELLOW)
        box(parent, "HazardStripe2", (cx + w / 4, 0.14, cz), (w / 2, 0.06, 2), (30, 30, 35))
        box(parent, "Crate1", (cx - w / 4, 0.8, cz + d / 4), (1.6, 1.6, 1.6), (120, 90, 60))
        box(parent, "Crate2", (cx - w / 4 + 1.8, 0.6, cz + d / 4), (1.2, 1.2, 1.2), (120, 90, 60))
        sign(parent, "SignDanger", (cx, 4.6, cz - d / 2 + 1), (8, 1.6, 0.4), "⚠ DANGER — AUTHORIZED ONLY ⚠", "FF4040", col=(60, 30, 35))
        pointlight(parent, "AlarmLight", (cx - w / 2 + 2, 4.2, cz - d / 2 + 2), RED, brightness=3, rng=30)
        pointlight(parent, "AlarmLight", (cx + w / 2 - 2, 4.2, cz - d / 2 + 2), RED, brightness=3, rng=30)
    elif kind == "secret":
        cyl(parent, "SecretPad", (cx, 0.2, cz), 3.0, 0.4, GOLD)
        box(parent, "Chest", (cx + 6, 0.7, cz + 4), (1.8, 1.0, 1.2), (150, 110, 40))
        box(parent, "ChestLid", (cx + 6, 1.3, cz + 4), (1.9, 0.4, 1.3), GOLD)
        for i in range(4):
            ball(parent, "CaveRock", (cx + math.cos(i * 1.57) * 12, 3, cz + math.sin(i * 1.57) * 12), 5, (90, 80, 110))
        box(parent, "Waterfall", (cx - 12, 6, cz - 6), (0.5, 12, 8), WATER, transparency=0.5, cancollide=False)
        pointlight(parent, "SecretGlow", (cx, 4, cz), (180, 120, 255), brightness=3, rng=30)
        sign(parent, "SignSecret", (cx + 8, 2.2, cz - 8), (5, 1.4, 0.3), "❓ ??? ❓", "B080FF")


def make_enclosure(parent, eid, cx, cz, title, ground, fence, kind):
    w = d = 50 if kind in ("danger", "secret") else 46
    m = model(parent, "Enclosure_" + eid)
    stringvalue(m, "EnclosureId", eid)
    box(m, "Ground", (cx, 0.06, cz), (w, 0.12, d), ground)
    part(m, "Bounds", cf((cx, 5, cz)), (w - 6, 1, d - 6), WHITE, anchored=True, transparency=1.0, cancollide=False)
    half = w / 2
    # clôture: poteaux + 2 lisses par côté, avec porte côté place centrale
    gate_side = None
    ang = math.atan2(-cz, -cx)  # direction vers le centre
    # côté le plus proche du centre: choisir parmi 0:+x 1:-x 2:+z 3:-z
    sides = [(1, 0, "x"), (-1, 0, "x"), (0, 1, "z"), (0, -1, "z")]
    best, bestdot = 0, -2
    for i, (sx, sz, _) in enumerate(sides):
        dot = sx * -cx + sz * -cz
        if dot > bestdot:
            bestdot, best, gate_side = dot, i, i
    n = 8
    for si, (sx, sz, axis) in enumerate(sides):
        if si == gate_side:
            continue
        for i in range(n):
            t = -half + (i + 0.5) * (w / n)
            if axis == "x":
                px, pz = cx + sx * (half - 0.25), cz + t
                box(m, "Post", (px, 1.2, pz), (0.5, 2.4, 0.5), fence)
                box(m, "RailLo", (px, 0.8, pz), (0.3, 0.3, w), fence)
                box(m, "RailHi", (px, 1.8, pz), (0.3, 0.3, w), fence)
            else:
                px, pz = cx + t, cz + sz * (half - 0.25)
                box(m, "Post", (px, 1.2, pz), (0.5, 2.4, 0.5), fence)
                box(m, "RailLo", (px, 0.8, pz), (w, 0.3, 0.3), fence)
                box(m, "RailHi", (px, 1.8, pz), (w, 0.3, 0.3), fence)
    # porte (arche + pancarte)
    sx, sz, axis = sides[gate_side]
    gx, gz = (cx + sx * (half - 0.25), cz) if axis == "x" else (cx, cz + sz * (half - 0.25))
    box(m, "GatePost1", (gx + (3 if axis == "x" else 0), 1.8, gz + (3 if axis == "z" else 0)), (0.6, 3.6, 0.6), fence)
    box(m, "GatePost2", (gx - (3 if axis == "x" else 0), 1.8, gz - (3 if axis == "z" else 0)), (0.6, 3.6, 0.6), fence)
    sign(m, "GateSign", (gx, 4.4, gz), (10, 1.6, 0.5), title, "FFFFFF", col=fence)
    # zone de nourrissage
    cyl(m, "FeedPad", (cx + w * 0.22, 0.16, cz - d * 0.22), 3, 0.3, YELLOW)
    # déco thématique
    decor(m, kind, cx, cz, w, d)
    return m


# =====================================================================
#  MAP COMPLÈTE
# =====================================================================
def build_map(workspace):
    # baseplate + limites de promenade
    box(workspace, "Baseplate", (0, -0.5, 0), (420, 1, 420), GRASS_DARK)
    mapf = folder(workspace, "Map")
    part(mapf, "MapBounds", cf((0, 5, 0)), (390, 1, 390), WHITE, anchored=True, transparency=1.0, cancollide=False)

    # haie périphérique
    for (x, z, sx, sz) in [(0, -205, 420, 6), (0, 205, 420, 6), (-205, 0, 6, 420), (205, 0, 6, 420)]:
        box(mapf, "Hedge", (x, 1.5, z), (sx, 3, sz), LEAF_DARK)

    # ---- chemins ----
    path(mapf, 0, 30, 0, 180, 12)          # entrée
    path(mapf, 0, 0, 75, 80, 8)
    path(mapf, 0, 0, -75, 80, 8)
    path(mapf, 0, 0, 80, -80, 8)
    path(mapf, 0, 0, -80, -80, 8)
    path(mapf, 0, 0, 145, 0, 8)
    path(mapf, 0, 0, -145, 0, 8)
    path(mapf, 0, 0, 0, -145, 8)
    path(mapf, 0, 0, 60, 145, 8)
    path(mapf, 0, 0, -150, 140, 8)
    path(mapf, 0, 0, -165, -30, 8)
    path(mapf, 0, 0, 165, 60, 8)
    path(mapf, -145, 0, -165, -30, 6)      # accès caché vers la zone secrète
    path(mapf, -165, -30, 170, -150, 6)

    # ---- ZONE A : entrée ----
    ent = folder(mapf, "Entrance")
    box(ent, "PillarL", (-7, 4, 172), (2.4, 8, 2.4), WHITE)
    box(ent, "PillarR", (7, 4, 172), (2.4, 8, 2.4), WHITE)
    box(ent, "TopBeam", (0, 8.6, 172), (16.4, 1.6, 2.4), ORANGE)
    sign(ent, "MainSign", (0, 8.6, 172), (14, 2.2, 0.5), "🦁 DON'T FEED THE WRONG ANIMAL 🧬", "FFE680", col=(40, 50, 90))
    box(ent, "Booth", (11, 1.5, 166), (5, 3, 4), TURQ)
    box(ent, "BoothRoof", (11, 3.3, 166), (5.6, 0.5, 4.6), ORANGE)
    sign(ent, "TicketSign", (11, 2.6, 168.1), (4, 1, 0.3), "🎟️ TICKETS", "FFFFFF", col=(30, 120, 120))
    for z in (150, 132):
        cyl(ent, "BarrierPost1", (-4, 0.8, z), 0.12, 1.6, RED)
        cyl(ent, "BarrierPost2", (4, 0.8, z), 0.12, 1.6, RED)
        box(ent, "Barrier", (0, 1.3, z), (8.4, 0.3, 0.3), WHITE)
    bench(ent, -7, 152, yaw=math.pi / 2)
    bench(ent, 7, 146, yaw=-math.pi / 2)
    for i in range(4):
        tree(ent, -14 - i * 3, 160 + i * 6, 1.0 + i * 0.15)
        tree(ent, 14 + i * 3, 158 - i * 5, 1.0 + i * 0.1, LEAF_DARK)
    for i in range(10):
        flower(ent, random.uniform(-18, 18), random.uniform(135, 178))

    # PNJ guide
    npc = welded_model(ent, "GuideNPC", cf((-9, 1.2, 166)), [
        P("Body", (-9, 1.2, 166), (1.1, 1.6, 0.6), ORANGE),
        B("Head", (-9, 2.4, 166), 0.55, (250, 220, 180)),
        B("EyeL", (-8.8, 2.5, 166.5), 0.1, (20, 20, 20)),
        B("EyeR", (-9.2, 2.5, 166.5), 0.1, (20, 20, 20)),
        P("LegL", (-8.75, 0.3, 166), (0.35, 0.6, 0.35), DARK),
        P("LegR", (-9.25, 0.3, 166), (0.35, 0.6, 0.35), DARK),
    ])
    stringvalue(npc, "NPCText", "🧑‍🏫 Zoo Guide Bob")
    proximityprompt(npc.root, "Zoo Guide Bob", "Talk", 8)

    # ---- ZONE F : place centrale ----
    plaza = folder(mapf, "Plaza")
    cyl(plaza, "PlazaFloor", (0, 0.1, 0), 30, 0.2, PATH)
    part(plaza, "Bounds", cf((0, 5, 0)), (56, 1, 56), WHITE, anchored=True, transparency=1.0, cancollide=False)
    cyl(plaza, "FountainBase", (0, 0.5, 0), 6, 1.0, (120, 140, 170))
    cyl(plaza, "FountainWater", (0, 1.05, 0), 5.4, 0.4, WATER, transparency=0.35, cancollide=False)
    cyl(plaza, "FountainPillar", (0, 2.5, 0), 1.0, 3.0, STONE)
    ball(plaza, "FountainTop", (0, 4.4, 0), 1.6, BLUE)
    pointlight(plaza, "FountainLight", (0, 4.6, 0), (140, 190, 255), brightness=2, rng=25)
    # panneaux de classement
    for i, (bx, bz, key) in enumerate([(16, 0, "Coins"), (-8, 13.9, "Animals"), (-8, -13.9, "Mutations")]):
        box(plaza, "BoardPost", (bx, 1.5, bz), (0.5, 3, 0.5), WOOD)
        bp = sign(plaza, "Board" + key, (bx, 3.4, bz), (6, 2.6, 0.4), "Loading...", "FFE680", col=(35, 40, 60))
        stringvalue(bp, "Board", key)
    # statues
    for (sx, sz) in [(-20, 10), (20, -10)]:
        box(plaza, "Pedestal", (sx, 0.5, sz), (3, 1, 3), STONE)
        box(plaza, "Column", (sx, 2, sz), (1.2, 2, 1.2), STONE)
        ball(plaza, "Statue", (sx, 3.8, sz), 1.3, LEAF)
    # estrade d'événement
    cyl(plaza, "EventStage", (0, 0.25, -20), 4, 0.5, PURPLE)
    sign(plaza, "StageSign", (0, 2.2, -20), (6, 1.2, 0.3), "🎪 EVENT STAGE", "FFFFFF", col=(90, 50, 140))
    for (fx, fz) in [(-12, 18), (12, 18), (-12, -18), (12, -18)]:
        box(plaza, "FlowerBed", (fx, 0.3, fz), (6, 0.6, 6), WOOD)
        for j in range(4):
            flower(plaza, fx - 2 + j * 1.3, fz - 1 + (j % 2) * 2)
    for (lx, lz) in [(-10, 25), (10, 25), (-10, -25), (10, -25), (0, 28), (25, 0), (-25, 0)]:
        lamp(plaza, lx, lz)
    bench(plaza, -6, 20, yaw=0)
    bench(plaza, 6, -20, yaw=math.pi)

    # ---- ZONE B : enclos ----
    encf = folder(mapf, "Enclosures")
    for (eid, cx, cz, title, ground, fence, kind) in ENCLOSURES:
        make_enclosure(encf, eid, cx, cz, title, ground, fence, kind)

    # ---- ZONE C : laboratoire ----
    lab = model(mapf, "Laboratory")
    lx, lz = -165, -30
    box(lab, "Floor", (lx, 0.1, lz), (44, 0.2, 32), (200, 205, 215))
    # murs (porte au sud, x centré sur lx, largeur 6)
    box(lab, "WallN", (lx, 3.5, lz - 16), (44, 7, 1), WHITE)
    box(lab, "WallS1", (lx - 22 + 3, 3.5, lz + 16), (44 - 6, 7, 1), WHITE)
    box(lab, "WallS2", (lx + 3, 5.5, lz + 16), (6, 3, 1), WHITE)  # linteau au-dessus de la porte
    box(lab, "WallW", (lx - 22, 3.5, lz), (1, 7, 32), WHITE)
    box(lab, "WallE", (lx + 22, 3.5, lz), (1, 7, 32), WHITE)
    box(lab, "Trim", (lx, 6.8, lz - 16), (44, 0.5, 1.2), TURQ)
    box(lab, "Trim2", (lx, 6.8, lz + 16), (44, 0.5, 1.2), TURQ)
    box(lab, "Roof", (lx, 7.4, lz), (46, 0.6, 34), (50, 60, 90))
    sign(lab, "LabSign", (lx, 8.3, lz + 16.4), (18, 1.8, 0.5), "🧪 MUTATION LAB 🧪", "B080FF", col=(60, 40, 100))
    # fenêtres
    for i in range(4):
        box(lab, "Window", (lx + 22 - 0.4, 4, lz - 12 + i * 8), (0.3, 2, 5), (150, 210, 255), transparency=0.4, cancollide=False)
    # machine centrale
    cyl(lab, "MachineCore", (lx, 0.75, lz), 5.5, 1.5, (60, 62, 75))
    cyl(lab, "MachineGlass", (lx, 3.5, lz), 3.2, 4.0, (120, 200, 255), transparency=0.45, cancollide=False)
    ball(lab, "MachineOrb", (lx, 3.5, lz), 1.8, (180, 90, 255))
    pointlight(lab, "MachineLight", (lx, 3.8, lz), (190, 100, 255), brightness=4, rng=30)
    ball(lab, "MachineDome", (lx, 6.2, lz), 2.2, (70, 75, 95))
    cyl(lab, "Antenna", (lx, 7.6, lz), 0.12, 2.2, METAL)
    cyl(lab, "Ring", (lx, 0.2, lz), 6.5, 0.4, ORANGE)
    # tuyaux
    for i, yy in enumerate([4.5, 5.5, 6.2]):
        cyl(lab, "Pipe", (lx + 13, yy, lz - 8 + i * 6), 0.35, 18, METAL, pitch=math.pi / 2)
    # cuves
    for i, col in enumerate([(90, 230, 90), (180, 90, 255), (255, 160, 60)]):
        tx = lx - 18
        tz = lz - 10 + i * 10
        cyl(lab, "TankGlass", (tx, 2, tz), 1.6, 4, (160, 220, 255), transparency=0.5, cancollide=False)
        cyl(lab, "TankLiquid", (tx, 1.4, tz), 1.4, 2.6, col, transparency=0.2)
    # écrans
    for i, txt in enumerate(["MUTATION CORE v2.0", "⚠ HANDLE WITH CARE", "STATUS: ONLINE"]):
        sign(lab, "Screen", (lx - 14 + i * 9, 4.5, lz - 15.6), (6, 2.4, 0.3), txt, "7CFC60", col=(20, 25, 40))
    # console interactive
    console = box(lab, "MachineConsole", (lx + 8, 1, lz + 8), (4, 2, 2), (45, 50, 70))
    sign(lab, "ConsoleSign", (lx + 8, 2.4, lz + 8), (4, 0.9, 0.3), "🧬 CONSOLE", "C080FF", col=(30, 35, 55))
    proximityprompt(console, "Mutation Machine", "Use", 10)
    # bandes de danger au sol
    for i in range(4):
        box(lab, "Hazard", (lx - 8 + i * 5, 0.13, lz + 4), (3, 0.06, 0.8), YELLOW if i % 2 == 0 else (30, 30, 35))
    pointlight(lab, "LabLight", (lx, 6.8, lz - 8), (255, 255, 240), brightness=2, rng=30)
    pointlight(lab, "LabLight", (lx, 6.8, lz + 8), (255, 255, 240), brightness=2, rng=30)

    # ---- ZONE D : boutique ----
    shop = model(mapf, "Shop")
    sx, sz = 165, 60
    box(shop, "Floor", (sx, 0.1, sz), (36, 0.2, 28), (235, 220, 190))
    box(shop, "WallN", (sx, 3.5, sz - 14), (36, 7, 1), WHITE)
    box(shop, "WallS", (sx, 3.5, sz + 14), (36, 7, 1), WHITE)
    box(shop, "WallE", (sx + 18, 3.5, sz), (1, 7, 28), WHITE)
    box(shop, "WallW1", (sx - 18, 3.5, sz - 8), (1, 7, 12), WHITE)
    box(shop, "WallW2", (sx - 18, 5.5, sz + 8), (1, 3, 12), WHITE)  # porte côté ouest
    box(shop, "Roof", (sx, 7.4, sz), (38, 0.6, 30), ORANGE)
    sign(shop, "ShopSign", (sx, 8.2, sz - 14.4), (16, 2, 0.5), "🛒 ZOO SHOP 🛒", "FFFFFF", col=(200, 100, 30))
    # auvent rayé
    for i in range(6):
        box(shop, "Awning", (sx - 18, 5.5, sz - 12 + i * 4), (1.2, 0.3, 3.6), ORANGE if i % 2 == 0 else WHITE)
    # comptoir interactif
    counter = box(shop, "ShopCounter", (sx - 12, 1.1, sz - 6), (8, 2.2, 2.5), (180, 120, 60))
    sign(shop, "CounterSign", (sx - 12, 2.6, sz - 6), (6, 1, 0.3), "💰 SHOP", "FFE680", col=(140, 90, 40))
    proximityprompt(counter, "Zoo Shop", "Open Shop", 10)
    # rayons + présentoirs + panneaux de prix
    for i in range(3):
        box(shop, "Shelf", (sx + 8 + i * 4, 2, sz - 11), (3, 4, 1.2), (150, 100, 60))
        for j in range(3):
            box(shop, "Item", (sx + 8 + i * 4, 1.2 + j * 1.3, sz - 11.8), (1, 1, 0.8),
                [(255, 140, 40), (90, 220, 90), (200, 90, 255), (255, 220, 60)][(i + j) % 4])
    sign(shop, "PriceSign1", (sx + 10, 5, sz - 11), (6, 1, 0.3), "🥕 Carrot 10🪙  🍎 Apple 25🪙", "FFE680", col=(60, 60, 80))
    sign(shop, "PriceSign2", (sx + 10, 5, sz - 6), (6, 1, 0.3), "🍬 Candy 200🪙  🧪 Potion 1200🪙", "FFE680", col=(60, 60, 80))
    sign(shop, "PriceSign3", (sx + 10, 5, sz - 1), (6, 1, 0.3), "🥚 Egg 800🪙  🌟 Mythic 25💎", "FFE680", col=(60, 60, 80))
    box(shop, "DisplayCase", (sx - 12, 1, sz + 6), (6, 2, 3), (200, 230, 255), transparency=0.4, cancollide=False)
    ball(shop, "DisplayEgg", (sx - 12, 2.4, sz + 6), 0.8, WHITE)
    pointlight(shop, "ShopLight", (sx, 6.8, sz), (255, 250, 230), brightness=2, rng=30)

    # lampadaires le long des chemins
    for (lx2, lz2) in [(0, 60), (0, 100), (40, 40), (-40, 40), (40, -40), (-40, -40),
                       (80, 0), (-80, 0), (0, -80), (0, 110), (30, 110), (-80, 70), (80, 70), (120, 30), (-120, -70)]:
        lamp(mapf, lx2, lz2)

    # arbres / fleurs aléatoires hors enclos
    rnd = random.Random(42)
    enc_rects = [(cx, cz, 30) for (_, cx, cz, _, _, _, _) in ENCLOSURES]
    enc_rects += [(0, 0, 34), (-165, -30, 26), (165, 60, 22)]

    def in_restricted(x, z):
        for (cx, cz, r) in enc_rects:
            if abs(x - cx) < r and abs(z - cz) < r:
                return True
        return False

    placed = 0
    while placed < 30:
        x = rnd.uniform(-190, 190)
        z = rnd.uniform(-190, 190)
        if in_restricted(x, z):
            continue
        tree(mapf, x, z, rnd.uniform(0.8, 1.6), LEAF if rnd.random() < 0.7 else LEAF_DARK)
        placed += 1
    for i in range(70):
        x = rnd.uniform(-195, 195)
        z = rnd.uniform(-195, 195)
        if not in_restricted(x, z):
            flower(mapf, x, z)
    for i in range(12):
        x = rnd.uniform(-190, 190)
        z = rnd.uniform(-190, 190)
        if not in_restricted(x, z):
            rock(mapf, x, z, rnd.uniform(0.6, 1.4))
    return mapf
