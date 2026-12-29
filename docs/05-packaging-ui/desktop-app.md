# Lot 5 — App double-clic (macOS / Windows / Linux)

Objectif : lancer l'updater **par un double-clic**, sans terminal, **sans compte payant**
Apple/Microsoft (donc **binaires non signés**).

## Trois façons de l'obtenir

### 1. Récupérer l'app prête à l'emploi (recommandé) — zéro commande locale
La CI GitHub (`.github/workflows/build-apps.yml`) compile les 3 plateformes à chaque push
et à chaque tag `vX.Y.Z`. On télécharge le `.zip` de son OS depuis :
- l'onglet **Actions** → le run → **Artifacts**, ou
- la **Release** (si on a poussé un tag `git tag v0.1.0 && git push --tags`).

Sur **macOS**, deux fichiers plus légers sont publiés (un par architecture, ≈ moitié de la
taille d'un binaire universel) : `NumWorks-Updater-macos-arm64.zip` pour les Mac Apple Silicon
(M1 et suivants) et `NumWorks-Updater-macos-x86_64.zip` pour les Mac Intel. En cas de doute :
menu  → « À propos de ce Mac » indique la puce.

#### Quel zip prendre — trois canaux

Chaque release publie trois familles de binaires. Le nom du fichier suffit à les distinguer, et
les planchers ci-dessous sont **mesurés dans les binaires livrés**
([`nwupdater.tools.binary_floor`](../../src/nwupdater/tools/binary_floor.py)), pas déduits d'un
tag de paquet.

| Canal | Nom du zip | Plancher système | Pour qui |
|---|---|---|---|
| **natif** | `…-native-…` | macOS 13 · glibc 2.34 · Windows 10 | poste récent, fenêtre Qt, pas de navigateur |
| **compatibilité** (défaut) | `NumWorks-Updater-…` | macOS 10.13 · glibc 2.34 · Windows 8.1 | tout le monde ; ouvre une page locale dans le navigateur déjà installé |
| **figé** | `…-legacy-…` | **macOS 10.12 · glibc 2.17 · Windows 8.1** | Mac Intel resté en Sierra, Ubuntu 20.04/CentOS 7, machines de salle gelées |

Le canal **figé** livre le **même code** que les autres — ce n'est pas une vieille version de
l'app, c'est la version courante compilée avec un outillage volontairement ancien. Détail des
épingles et de la politique de gel : [`legacy-channel.md`](legacy-channel.md).

#### La page de téléchargement choisit pour le visiteur

La page publique ([`site/index.html`](../../site/index.html)) lit les releases en direct sur
l'API GitHub. Elle classe chaque zip par son nom (édition, système, processeur), donc un nouveau
fichier apparaît sans retoucher la page. Elle propose un seul bouton, choisi ainsi :

- **Système** : l'identification du navigateur (`userAgent`), sinon `navigator.platform`.
- **Version du système** : réelle dès qu'elle diffère de la valeur figée par les navigateurs
  (macOS 10.15, Windows NT 10.0). Sinon, Chrome et Edge la donnent via `platformVersion`.
  En dessous du plancher de l'édition navigateur, la page passe sur l'édition figée. En dessous
  de celui de l'édition native, elle grise l'édition native.
- **Processeur** : Chrome et Edge le donnent (`architecture`). Pour un Mac, macOS 10.15 ou moins
  (ou Safari 13 ou moins) implique Intel, et macOS 27 ou plus implique Apple Silicon. Sinon la
  page lit le GPU : Firefox le nomme (« Apple M1 » ou un GPU Intel/AMD), Safari masque son nom
  mais seul Apple Silicon décode les textures ASTC. À défaut, Intel, qui tourne aussi sur Apple
  Silicon via Rosetta. Une supposition est affichée comme telle.
- **Édition** : navigateur par défaut. C'est une préférence, que la page ne devine pas.

« Pas le bon fichier ? Choisir… » déplie un sélecteur système / processeur / édition, avec la
raison de chaque combinaison absente. « Ce que votre navigateur révèle » liste les indices lus,
utile pour un signalement. Le tableau « Tous les fichiers » et les versions précédentes suivent.
La version de Linux (glibc) n'est jamais détectable : l'édition figée y reste un choix manuel.

### 2. Compiler en local (une commande) — nécessite Python + PyInstaller
```bash
pip install pyinstaller pillow .
python packaging/icon/generate_icons.py --arrow up   # icônes .icns/.ico/.png
pyinstaller packaging/nwupdater.spec --noconfirm     # -> dist/
```
Résultat dans `dist/` : `NumWorks Updater.app` (macOS) · `NumWorks Updater.exe` (Windows) ·
`NumWorks Updater` (Linux).

### 3. Lanceurs zéro-build (si Python est déjà installé)
Doubles-clics sans rien compiler (`packaging/launchers/`) :
- macOS : `NumWorks Updater.command` (1ère fois : clic droit → Ouvrir)
- Windows : `NumWorks Updater.bat`
- Linux : `numworks-updater.desktop`

## Premier lancement d'un binaire NON signé (le « développeur non identifié »)

> Version utilisateur, pas à pas : [`FAQ.md`](../../FAQ.md).

Aucun compte payant → l'OS affiche un avertissement **une seule fois** :

| OS | Message | Contournement (une fois) |
|----|---------|--------------------------|
| macOS 12 – 14 | « Apple ne peut pas vérifier qu'il ne contient pas de logiciel malveillant » (ou « développeur non identifié ») | **Clic droit → Ouvrir** → Ouvrir. (ou `xattr -dr com.apple.quarantine "NumWorks Updater.app"`) |
| macOS 15 + | « Apple n'a pas pu vérifier… » | Clic droit → Ouvrir ne suffit plus : **Réglages Système → Confidentialité et sécurité → Ouvrir quand même** (ou la commande `xattr` ci-dessus) |
| Windows | « Windows a protégé votre PC » (SmartScreen) | **Informations complémentaires → Exécuter quand même** |
| Linux | — | `chmod +x "NumWorks Updater"` puis lancer (selon le gestionnaire de fichiers) |

**macOS sans aucune alerte** : `curl -fsSL https://raw.githubusercontent.com/1e1/epsilon-updater/main/scripts/install-macos.sh | bash`.
Gatekeeper ne bloque que les fichiers marqués `com.apple.quarantine`, que les navigateurs posent
et que `curl` ne pose pas. Le script choisit l'édition et l'architecture, installe dans
`~/Applications` puis ouvre l'app. Un `.command` livré dans le zip ne servirait à rien : il hérite
de la quarantaine et Gatekeeper le bloque comme l'app.

## Comportement de l'app

- Démarre le serveur local sur un **port libre** (127.0.0.1) et **ouvre le navigateur**.
- **Instance unique** : un 2ᵉ double-clic ne relance pas de serveur — il **rouvre l'onglet**
  de l'instance déjà lancée (détectée via un fichier `instance.json` + sonde `/api/ping`).
- **Arrêt automatique sur inactivité** : la page envoie un *heartbeat* (`/api/ping`) toutes
  les 30 s tant que l'onglet est ouvert. Onglet/navigateur fermé → plus de heartbeat → le
  serveur **s'arrête seul** après le délai d'inactivité (**15 min** par défaut,
  `NWUPDATER_IDLE_TIMEOUT` en secondes, `0` pour désactiver).
- Fenêtre sans console (`console=False`). Arrêt manuel : bouton **Quitter** dans la page
  (`POST /api/quit`), ou fermer le processus.
- **USB réel + branchement à chaud** : l'app **détecte une vraie calculatrice** au démarrage
  (`pyusb` + `libusb` bundlés via `libusb-package`). Si aucune n'est branchée, elle **reste
  déconnectée** (elle ne bascule **jamais** en démo silencieusement) : la page scanne toutes les
  4 s et **attache automatiquement** une calculatrice branchée *après* le lancement. Pendant
  qu'une vraie calculatrice est connectée, un test de vivacité (`GET /api/device/health`, DFU
  GETSTATE bénin, sérialisé avec les opérations) **détecte le débranchement** et repasse en mode
  scan. La **démo virtuelle** (badge DÉMO) est **explicite** : `NWUPDATER_DEMO=1` / `--demo`, ou
  le bouton « Explorer une démo » de la page. Le bouton « Capturer la séquence » fonctionne sur
  le vrai matériel dans l'app packagée.

> Réglages équivalents en CLI : `nwupdater ui --single-instance --idle-timeout 900`.
>
> Brancher simplement la calc allumée suffit (DFU « userland »). Pour la **récupération** (OS
> non démarrable) et les combinaisons de touches **par modèle**, voir
> [../01-specs/hardware-variants.md](../01-specs/hardware-variants.md).

## Icône

- Source : `packaging/icon/icon.svg` + `generate_icons.py` (dessin vectoriel du « N », sans
  dépendance de police) → `icon.icns` (macOS), `icon.ico` (Windows), `icon_256.png` (Linux).
- Changer le sens de la flèche : `generate_icons.py --arrow down`.

## Pourquoi PyInstaller (et pas un simple script)

Un binaire PyInstaller **embarque Python** → l'utilisateur final n'a **rien à installer**.
On ne peut pas cross-compiler : chaque OS se compile sur sa propre machine — d'où la **CI
multi-OS** qui évite d'avoir un Mac + un PC + un Linux sous la main.

## Variante « fenêtre native » (V3)

La même app existe en **fenêtre native**, sans navigateur :

```bash
pip install pyinstaller pillow '.[gui]'
python packaging/icon/generate_icons.py --arrow up
pyinstaller packaging/nwupdater-gui.spec --noconfirm   # -> dist/
```

Elle est publiée **par architecture**, comme l'app navigateur :
`NumWorks-Updater-native-{macos-arm64, macos-x86_64, windows-x86_64, linux-x86_64, linux-arm64}.zip`.
Le nom **sans** `native` reste le canal de compatibilité, et c'est lui que propose le site.

Différences avec l'app décrite ci-dessus : ~38 Mo zippés au lieu de 6, **aucun serveur local ni
navigateur**, et — Qt étant sous LGPL — une livraison en **dossier** (bibliothèques séparées et
remplaçables) sur les trois OS, pas en fichier unique. Elle exige aussi glibc ≥ 2.34 / macOS ≥ 13,
là où l'app navigateur descend à macOS 10.13 / glibc 2.34 — et à **macOS 10.12 / glibc 2.17** dans
le [canal figé](legacy-channel.md) : c'est précisément pourquoi **les trois sont publiées**.

Détail : [`native-ui-implementation.md`](native-ui-implementation.md) ·
[`native-ui-feasibility.md`](native-ui-feasibility.md).
