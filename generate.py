"""Assemble le projet complet et génère DON'T_FEED_THE_WRONG_ANIMAL.rbxlx (format XML Roblox Studio)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from gen_xml import (Item, header, footer, folder, script_item, remote_event,
                     remote_function, box)
from gen_map import build_map, build_animals, build_accessories, GRASS_DARK

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ROOT, "src")
OUT = os.path.join(ROOT, "output", "DONT_FEED_THE_WRONG_ANIMAL.rbxlx")


def read(rel):
    with open(os.path.join(SRC, rel), "r", encoding="utf-8") as f:
        return f.read()


def build():
    lines = header()
    root_items = []

    # ---------- Workspace ----------
    ws = Item("Workspace", "Workspace")
    build_map(ws)
    folder(ws, "Zoo")
    folder(ws, "EventDrops")
    spawn = Item("SpawnLocation", "Spawn")
    spawn.p_cframe("CFrame", __import__("gen_xml").cf((0, 0.6, 178)))
    spawn.p_vector3("Size", (10, 1, 5))
    spawn.p_color3("Color", (120, 200, 120))
    spawn.p_bool("Anchored", True)
    spawn.p_bool("Enabled", True)
    spawn.p_bool("Neutral", True)
    spawn.p_float("Duration", 0)
    ws.add(spawn)
    root_items.append(ws)

    # ---------- Lighting ----------
    lighting = Item("Lighting", "Lighting")
    lighting.p_float("Brightness", 1.4)
    lighting.p_color3("Ambient", (110, 110, 120))
    lighting.p_color3("OutdoorAmbient", (130, 140, 150))
    lighting.p_float("ClockTime", 14)
    lighting.p_float("FogEnd", 500)
    root_items.append(lighting)

    # ---------- ReplicatedStorage ----------
    rs = Item("ReplicatedStorage", "ReplicatedStorage")
    remotes = folder(rs, "Remotes")
    for ev in ["FeedAnimal", "BuyItem", "BuyUpgrade", "MachineMutate", "ClaimQuest",
               "TutorialDone", "StateSync", "CurrencyChanged", "AnimalSpawned",
               "AnimalMutated", "AnimalReact", "EventAnnounce", "EventEnd", "Toast",
               "OpenShop", "OpenMachine", "MachineFx"]:
        remote_event(remotes, ev)
    for fn in ["GetState", "GetShop", "GetInventory", "GetCollection", "GetQuests",
               "GetUpgrades", "GetLeaderboard"]:
        remote_function(remotes, fn)

    modules = folder(rs, "Modules")
    for name in ["GameConfig", "RarityConfig", "AnimalConfig", "FoodConfig",
                 "MutationConfig", "EventConfig", "QuestConfig", "UpgradeConfig",
                 "ShopConfig", "i18n"]:
        script_item(modules, name, read("shared/%s.lua" % name), cls="ModuleScript")

    templates = folder(rs, "Templates")
    animals = folder(templates, "Animals")
    build_animals(animals)
    accessories = folder(templates, "Accessories")
    build_accessories(accessories)
    root_items.append(rs)

    # ---------- ServerScriptService ----------
    sss = Item("ServerScriptService", "ServerScriptService")
    script_item(sss, "MainServer", read("server/MainServer.lua"), cls="Script")
    services = folder(sss, "Services")
    for name in ["SecurityService", "DataService", "EconomyService", "AnimalService",
                 "MutationService", "EventService", "QuestService", "LeaderboardService",
                 "WorldUIService"]:
        script_item(services, name, read("server/%s.lua" % name), cls="ModuleScript")
    root_items.append(sss)

    # ---------- ServerStorage ----------
    root_items.append(Item("ServerStorage", "ServerStorage"))

    # ---------- StarterPlayer ----------
    sp = Item("StarterPlayer", "StarterPlayer")
    sps = folder(sp, "StarterPlayerScripts")
    for name in ["MainClient", "InteractionClient", "AnimalAnimator", "TutorialClient"]:
        script_item(sps, name, read("client/%s.lua" % name), cls="LocalScript")
    script_item(sps, "UICore", read("client/UICore.lua"), cls="ModuleScript")
    folder(sp, "StarterCharacterScripts")
    root_items.append(sp)

    # ---------- StarterGui / StarterPack / SoundService ----------
    root_items.append(Item("StarterGui", "StarterGui"))
    root_items.append(Item("StarterPack", "StarterPack"))
    root_items.append(Item("SoundService", "SoundService"))

    for it in root_items:
        lines.extend(it.emit(1))
    lines.extend(footer())

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

    size = os.path.getsize(OUT)
    print("OK -> %s (%.2f Mo, %d lignes)" % (OUT, size / 1e6, len(lines)))


if __name__ == "__main__":
    build()
