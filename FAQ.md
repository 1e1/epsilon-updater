# FAQ — installer et lancer NumWorks Updater

- [macOS refuse d'ouvrir l'app (« Apple ne peut pas vérifier… »)](#macos-refuse-douvrir-lapp)
- [Installer sur Mac sans aucune alerte](#installer-sur-mac-sans-aucune-alerte)
- [Quel fichier télécharger ?](#quel-fichier-télécharger)
- [L'app s'ouvre puis se ferme aussitôt (macOS)](#lapp-souvre-puis-se-ferme-aussitôt-macos)
- [Windows : « Windows a protégé votre PC »](#windows--windows-a-protégé-votre-pc)
- [Linux : rien ne se passe au double-clic](#linux--rien-ne-se-passe-au-double-clic)
- [La calculatrice n'est pas détectée](#la-calculatrice-nest-pas-détectée)

## macOS refuse d'ouvrir l'app

Au premier lancement, un double-clic affiche :

> Impossible d'ouvrir « NumWorks Updater » car Apple ne peut pas vérifier qu'il ne contient pas
> de logiciel malveillant.
>
> *(en anglais : “can't be opened because Apple cannot check it for malicious software. This
> software needs to be updated. Contact the developer for more information.”)*

**L'app n'est pas abîmée et n'a pas besoin d'une mise à jour.** Ce message apparaît pour toute app
téléchargée par un navigateur et non *notarisée* par Apple. La notarisation exige un compte
développeur payant, que ce projet bénévole n'a pas. Le double-clic ne propose jamais de bouton
pour passer outre ; il faut l'ouvrir autrement, **une seule fois** :

**macOS 12 Monterey, 13 Ventura, 14 Sonoma**

1. Dans le Finder, **clic droit** (ou Ctrl-clic) sur `NumWorks Updater.app`.
2. Choisir **Ouvrir** dans le menu.
3. La même alerte revient, mais avec un bouton **Ouvrir** : cliquer dessus.

Les lancements suivants se font par simple double-clic. *Vérifié sur un Mac Intel sous Monterey.*

**macOS 15 Sequoia et plus récents** (le clic droit ne suffit plus)

1. Double-cliquer l'app, puis fermer l'alerte.
2. Ouvrir **Réglages Système → Confidentialité et sécurité**.
3. En bas, en face de « NumWorks Updater a été bloqué », cliquer **Ouvrir quand même**, puis
   confirmer.

**Toutes versions, par le Terminal** : taper `xattr -dr com.apple.quarantine ` (avec l'espace
final), glisser l'app dans la fenêtre du Terminal, puis Entrée. L'app s'ouvre ensuite par
double-clic.

## Installer sur Mac sans aucune alerte

Coller cette ligne dans le **Terminal** :

```bash
curl -fsSL https://raw.githubusercontent.com/1e1/epsilon-updater/main/scripts/install-macos.sh | bash
```

Elle choisit le bon fichier pour ce Mac (Apple Silicon ou Intel, version de macOS), l'installe dans
`~/Applications` et l'ouvre. Aucune alerte : macOS ne contrôle que les fichiers téléchargés par un
navigateur, et `curl` n'en est pas un. Variantes : `… | bash -s -- --native` pour la fenêtre native
(macOS 12+), `… | bash -s -- --legacy` pour l'édition des anciens Mac. Le script est lisible dans
[`scripts/install-macos.sh`](scripts/install-macos.sh).

## Quel fichier télécharger ?

La [page de téléchargement](https://1e1.github.io/epsilon-updater/#download) le choisit pour vous.
Sinon :

| Ordinateur | Fichier |
|---|---|
| Mac Apple Silicon (M1…) | `NumWorks-Updater-macos-arm64.zip` (navigateur) ou `…-native-macos-arm64.zip` (fenêtre, macOS 12+) |
| Mac Intel, macOS 12 ou plus | `NumWorks-Updater-macos-x86_64.zip` (navigateur) ou `…-native-macos-x86_64.zip` (fenêtre) |
| Mac Intel, macOS 10.12 à 11 | `NumWorks-Updater-legacy-macos-x86_64.zip` |
| Windows 10 / 11 | `NumWorks-Updater-windows.zip` ou `…-native-windows-x86_64.zip` |
| Windows 8.1 | `NumWorks-Updater-legacy-windows-x86_64.zip` |
| Linux | `NumWorks-Updater-linux-x86_64.zip` / `-linux-arm64.zip` ; anciens systèmes : `…-legacy-linux-x86_64.zip` |

En cas de doute, l'édition **navigateur** (sans `native` dans le nom) fonctionne sur le plus de
machines.

> **v3.0.2** : ses fichiers `native-macos-*` exigent en réalité macOS 26 et se ferment aussitôt
> sur les versions antérieures. Prendre l'édition navigateur, ou une version plus récente.

## L'app s'ouvre puis se ferme aussitôt (macOS)

Ce n'est pas l'alerte ci-dessus : l'app a été autorisée, mais elle s'arrête au démarrage. Pour lire
l'erreur, glisser l'app dans le Terminal, compléter la ligne ainsi, puis Entrée :

```bash
"/chemin/vers/NumWorks Updater.app/Contents/MacOS/NumWorks Updater"
```

Un message `built for macOS XX which is newer than running OS` indique que ce fichier ne convient
pas à cette version de macOS (voir le tableau ci-dessus). Pour tout autre message, ouvrir une
[issue](https://github.com/1e1/epsilon-updater/issues) en le copiant.

## Windows : « Windows a protégé votre PC »

C'est SmartScreen, pour la même raison qu'Apple : l'exécutable n'est pas signé. Cliquer
**Informations complémentaires**, puis **Exécuter quand même**. Une seule fois.

## Linux : rien ne se passe au double-clic

Le fichier doit être exécutable : `chmod +x "NumWorks Updater"`, puis le lancer (depuis le
gestionnaire de fichiers ou le terminal).

## La calculatrice n'est pas détectée

- Brancher la calculatrice ; si besoin, la mettre en mode mise à jour (N0110 : appuyer sur RESET
  au dos en maintenant la touche 6 ; écran noir, LED allumée).
- Vérifier le câble : il doit transmettre les données, pas seulement la charge.
- La calculatrice branchée après le lancement est détectée automatiquement, inutile de relancer.
