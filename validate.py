"""Contrôles statiques du projet généré (pas de test Roblox possible ici)."""
import os
import re
import sys
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ROOT, "output", "DONT_FEED_THE_WRONG_ANIMAL.rbxlx")
SRC = os.path.join(ROOT, "src")

errors = []
warns = []

# 1. XML bien formé
tree = ET.parse(OUT)
root = tree.getroot()
assert root.tag == "roblox"
items = root.findall(".//Item")
print("Items: %d" % len(items))

# 2. Referents uniques + refs résolues
refs = {}
all_refs = set()
for it in items:
    r = it.get("referent")
    if r in all_refs:
        errors.append("referent dupliqué: %s" % r)
    all_refs.add(r)
    refs[r] = it
for ref in root.findall(".//Ref"):
    if ref.text not in all_refs:
        errors.append("Ref vers referent inconnu: %s (%s)" % (ref.text, ref.get("name")))
print("Referents: %d, Refs: %d" % (len(all_refs), len(root.findall('.//Ref'))))

# 3. Comptage par classe
from collections import Counter
classes = Counter(it.get("class") for it in items)
for c, n in sorted(classes.items()):
    print("  %-20s %d" % (c, n))

# 4. Remotes utilisés dans le Lua vs présents dans le XML
lua_files = []
for base, _, files in os.walk(SRC):
    for f in files:
        if f.endswith(".lua"):
            lua_files.append(os.path.join(base, f))
lua_all = "\n".join(open(p, encoding="utf-8").read() for p in lua_files)

xml_names = set()
for it in items:
    if it.get("class") in ("RemoteEvent", "RemoteFunction"):
        for props in it.findall("Properties"):
            for s in props.findall("string"):
                if s.get("name") == "Name":
                    xml_names.add(s.text)

used_remotes = set(re.findall(r"Remotes\.([A-Za-z0-9_]+)", lua_all))
used_remotes |= set(re.findall(r'Remotes:WaitForChild\("([A-Za-z0-9_]+)"\)', lua_all))
used_remotes |= set(re.findall(r"ReplicatedStorage\.Remotes\.([A-Za-z0-9_]+)", lua_all))
missing = used_remotes - xml_names
if missing:
    errors.append("Remotes utilisés mais absents du XML: %s" % sorted(missing))
extra = xml_names - used_remotes
if extra:
    warns.append("Remotes définis mais non référencés: %s" % sorted(extra))
print("Remotes utilisés: %d, définis: %d" % (len(used_remotes), len(xml_names)))

# 5. Modules require() cohérents
modules_in_xml = set()
for it in items:
    if it.get("class") == "ModuleScript":
        for props in it.findall("Properties"):
            for s in props.findall("string"):
                if s.get("name") == "Name":
                    modules_in_xml.add(s.text)
required = set(re.findall(r"require\(([^)]+)\)", lua_all))
req_names = set()
for r in required:
    m = re.findall(r"Modules\.([A-Za-z0-9_]+)", r) or re.findall(r"script\.Parent\.([A-Za-z0-9_]+)", r) \
        or re.findall(r"Services\.([A-Za-z0-9_]+)", r) or re.findall(r"script\.([A-Za-z0-9_]+)", r)
    req_names.update(m)
missing_mods = {m for m in req_names if m not in modules_in_xml and m not in ("Parent",)}
if missing_mods:
    errors.append("Modules require() introuvables: %s" % sorted(missing_mods))
print("Modules requis: %s" % sorted(req_names))

# 6. Animaux: 12 modèles + attribut Species
animal_models = set()
species = set()
for it in items:
    if it.get("class") == "Model":
        for props in it.findall("Properties"):
            for s in props.findall("string"):
                if s.get("name") == "Name":
                    animal_models.add(s.text)
for it in items:
    if it.get("class") == "StringValue":
        for props in it.findall("Properties"):
            for s in props.findall("string"):
                if s.get("name") == "Value" and s.text in (
                        "Blobcat", "Chompanda", "Crocoboom", "Fluffzilla", "ToxicBunny",
                        "Sharkdog", "BananaGorilla", "NightmareDuck", "PuddingTurtle",
                        "LavaPug", "SpaceChicken", "KingSlime"):
                    species.add(s.text)
missing_animals = {"Blobcat", "Chompanda", "Crocoboom", "Fluffzilla", "ToxicBunny", "Sharkdog",
                   "BananaGorilla", "NightmareDuck", "PuddingTurtle", "LavaPug",
                   "SpaceChicken", "KingSlime"} - species
if missing_animals:
    errors.append("Animaux manquants: %s" % sorted(missing_animals))
print("Espèces présentes: %d/12" % len(species))

# 7. Enclos: ids requis par AnimalConfig
enclosure_ids = set()
for it in items:
    if it.get("class") == "StringValue":
        for props in it.findall("Properties"):
            for s in props.findall("string"):
                if s.get("name") == "Value" and s.text in (
                        "meadow", "bamboo", "jungle", "pond", "swamp", "hills",
                        "wasteland", "pool", "danger", "secret"):
                    enclosure_ids.add(s.text)
need = {"meadow", "bamboo", "jungle", "pond", "swamp", "hills", "wasteland", "pool", "danger", "secret"}
if need - enclosure_ids:
    errors.append("Enclos manquants: %s" % sorted(need - enclosure_ids))
print("Enclos présents: %d/10" % len(enclosure_ids & need))

# 8. Sanity Luau: accolades/parenthèses équilibrées par fichier (approximatif, hors chaînes)
def strip_strings_comments(src):
    src = re.sub(r"--\[\[.*?\]\]", "", src, flags=re.S)
    src = re.sub(r"--[^\n]*", "", src)
    src = re.sub(r"\[\[.*?\]\]", '""', src, flags=re.S)
    src = re.sub(r'"(?:[^"\\]|\\.)*"', '""', src)
    src = re.sub(r"'(?:[^'\\]|\\.)*'", "''", src)
    return src

for p in lua_files:
    src = strip_strings_comments(open(p, encoding="utf-8").read())
    for a, b in [("{", "}"), ("(", ")"), ("[", "]")]:
        if src.count(a) != src.count(b):
            errors.append("Déséquilibre %s%s dans %s (%d vs %d)" % (a, b, os.path.basename(p), src.count(a), src.count(b)))
print("Fichiers Lua analysés: %d" % len(lua_files))

# 9. ProximityPrompts présents
n_prompts = classes.get("ProximityPrompt", 0)
if n_prompts < 3:
    errors.append("ProximityPrompt insuffisants: %d" % n_prompts)
print("ProximityPrompts: %d" % n_prompts)

print()
for w in warns:
    print("WARN:", w)
if errors:
    print("ERREURS:")
    for e in errors:
        print(" -", e)
    sys.exit(1)
print("VALIDATION OK")
