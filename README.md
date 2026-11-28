# 🦁 DON'T FEED THE WRONG ANIMAL — Projet Roblox

## Fichier livrable

- `output/DONT_FEED_THE_WRONG_ANIMAL.rbxlx` — **place Roblox Studio valide (format XML)**.

> ⚠️ Un `.rbxl` est un format **binaire propriétaire** que aucun outil hors Roblox Corp
> ne peut écrire directement. Le `.rbxlx` est le format XML officiel de Roblox Studio :
> il s'ouvre tel quel dans Studio (**File → Open**, choisir le `.rbxlx`) et peut être
> re-sauvegardé en `.rbxl` depuis Studio (**File → Save As → .rbxl**).

## Ouvrir dans Roblox Studio

1. Télécharger `DONT_FEED_THE_WRONG_ANIMAL.rbxlx`.
2. Roblox Studio → **File → Open** → sélectionner le fichier.
3. **Play** (F5) pour tester en solo, **Play Here** / plusieurs clients pour le multi-joueur.

## Régénérer le fichier depuis les sources

```bash
cd dontfeed
python3 generate.py     # régénère output/DONT_FEED_THE_WRONG_ANIMAL.rbxlx
python3 validate.py     # contrôles statiques (XML, refs, remotes, modules, Luau)
```

## Structure du projet (dans le .rbxlx et dans `src/`)

```
ReplicatedStorage
├── Remotes/            17 RemoteEvents + 7 RemoteFunctions
├── Modules/            GameConfig, RarityConfig, AnimalConfig, FoodConfig,
│                       MutationConfig, EventConfig, QuestConfig, UpgradeConfig,
│                       ShopConfig, i18n (structure prête pour le français)
└── Templates/          Animals/ (12 modèles 3D procéduraux), Accessories/ (Crown, Halo, Horns)
ServerScriptService
├── MainServer (Script) + Services/ (9 ModuleScripts):
│   Security, Data, Economy, Animal, Mutation, Event, Quest, Leaderboard, WorldUI
StarterPlayer/StarterPlayerScripts
└── MainClient, InteractionClient, AnimalAnimator, TutorialClient (LocalScripts) + UICore (ModuleScript)
Workspace
├── Baseplate, Spawn, Map/ (Entrance, Plaza, Enclosures[10], Laboratory, Shop, haies, chemins...)
├── Zoo/ (animaux vivants), EventDrops/
Lighting                    ambiance jour réglée
```

## Fonctionnalités terminées

- **Map complète** : entrée avec portique + enseigne 3D + PNJ guide, place centrale (fontaine, 3 classements 3D, statues, estrade), 8 enclos thématiques distincts (clôture, porte, pancarte, zone de nourrissage, décors), laboratoire futuriste (machine, cuves, tuyaux, écrans, console interactive), boutique (comptoir, rayons, prix), zone dangereuse (clôtures métal, alarmes rouges, panneaux), zone secrète cachée (cascade, trésor).
- **12 animaux** avec silhouettes propres : Blobcat, Chompanda, Crocoboom, Fluffzilla, Toxic Bunny, Sharkdog, Banana Gorilla, Nightmare Duck, Pudding Turtle, Lava Pug, Space Chicken, King Slime.
- **Déplacements autonomes** serveur (waypoints bornés par enclos) + animations procédurales client (queue, oreilles, mâchoire, hop).
- **Nourriture** : 10 aliments (prix, rareté, effet, probabilité de mutation configurables), inventaire, sélection UI, interaction proximité (E / tactile).
- **Mutations** : 10 mutations visuelles (échelle, teinte, lueur, particules, accessoires) + 7 raretés, toutes pondérées dans `MutationConfig`.
- **Machine à mutations** au labo (coût en Research, effet spectaculaire, révélation).
- **6 événements aléatoires** annoncés avec bannière + minuteur : Giant Escape, Food Storm, Mutation Night, Blackout, Golden Animal, Mega Monster (coopératif).
- **Économie** : Coins / Gems / Research, revenus passifs, achats vérifiés serveur.
- **Boutique** : nourriture, potions, œufs (3 tiers) — prix re-lus côté serveur.
- **7 améliorations** de zoo avec niveaux et coûts.
- **Quêtes quotidiennes** (3/jour, récompenses, claim UI).
- **Collection / Animal Index** avec silhouettes "❓" et jalons de récompense.
- **UI complète** runtime : HUD (monnaies + boutons), panneaux Shop/Inventaire/Collection/Quêtes/Upgrades/Machine, toasts, bannière d'événement, bouton FEED mobile, popup de mutation — coins arrondis, boutons larges.
- **Tutoriel** guidé en 7 étapes, skippable, non rejoué (flag sauvegardé).
- **Sauvegarde** DataStoreService : schéma versionné (v1), retry avec backoff, défauts, save périodique + au départ + BindToClose. **Non testé en production** (impossible ici) ; repli en mémoire si DataStore indisponible (test local).
- **Classements** : 3 OrderedDataStores (Coins, Animals, Mutations) avec **repli en mémoire** + panneaux 3D rafraîchis.
- **Sécurité** : toutes les actions passent par le serveur (distances, cooldowns, prix, quantités, ids assainis) ; le client n'est jamais cru.
- **i18n** : table `en` complète, `fr` en structure (fallback automatique).

## Fonctionnalités partielles / non faites

- Pas de Game Pass / Developer Products (structure prête, aucun ID inventé, aucun achat fictif).
- Pas de sons embarqués (aucun asset audio disponible hors Studio) — points d'extension faciles dans `EventClient`/`AnimalAnimator`.
- Pas de StreamingEnabled (map compacte ~420×420 studs, inutile ici).
- Pas d'animations Animator custom (remplacées par Tween/procédural, comme prévu dans le CDC).

## Tests réellement effectués (statiques — pas d'environnement Roblox ici)

- ✅ XML bien formé (parseur), 2004 instances, 2004 referents uniques, 378 refs résolues.
- ✅ 24/24 remotes utilisés dans le Lua existent dans le fichier ; 20/20 modules `require()` existent.
- ✅ 12/12 espèces, 10/10 enclos, 3 ProximityPrompts (labo, shop, PNJ).
- ✅ Équilibre accolades/parenthèses/crochets sur les 25 fichiers Luau (hors chaînes/commentaires).
- ❌ **Non testé** : exécution dans Roblox Studio, DataStores/OrderedDataStores en live, gameplay réel, perfs. À vérifier au premier Play test.

## Publier

1. Studio → **File → Save As → .rbxl** (conversion binaire) → **File → Publish to Roblox** (nouveau place).
2. Activer `API Services` (DataStores) dans Game Settings → Security si le jeu est publié.
3. Les DataStores nécessaires : `DFTWA_PlayerData_v1`, `DFTWA_LB_v1_Coins/Animals/Mutations` (créés automatiquement).
