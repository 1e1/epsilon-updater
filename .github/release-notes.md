## Quel fichier télécharger ?

| Votre ordinateur | Fichier |
|---|---|
| Mac Apple Silicon (M1…), macOS 12 ou plus | `NumWorks-Updater-native-macos-arm64.zip` (fenêtre) ou `NumWorks-Updater-macos-arm64.zip` (navigateur) |
| Mac Intel, macOS 12 Monterey ou plus | `NumWorks-Updater-native-macos-x86_64.zip` (fenêtre) ou `NumWorks-Updater-macos-x86_64.zip` (navigateur) |
| Mac Intel, macOS 10.12 à 11 | `NumWorks-Updater-legacy-macos-x86_64.zip` |
| Windows 10 / 11 | `NumWorks-Updater-native-windows-x86_64.zip` ou `NumWorks-Updater-windows.zip` |
| Windows 8.1 | `NumWorks-Updater-legacy-windows-x86_64.zip` |
| Linux récent (glibc 2.34+) | `NumWorks-Updater-native-linux-x86_64.zip`, `NumWorks-Updater-linux-x86_64.zip` ou `NumWorks-Updater-linux-arm64.zip` |
| Linux ancien (glibc 2.17+) | `NumWorks-Updater-legacy-linux-x86_64.zip` |

En cas de doute, l'édition **navigateur** (sans `native` dans le nom) est celle qui fonctionne
sur le plus de machines.

## macOS : installer sans alerte (recommandé)

Coller cette ligne dans le **Terminal** : elle choisit le bon zip pour ce Mac, l'installe dans
`~/Applications` et l'ouvre, **sans avertissement de sécurité** (un fichier téléchargé par `curl`
n'est pas mis en quarantaine).

```bash
curl -fsSL https://raw.githubusercontent.com/1e1/epsilon-updater/main/scripts/install-macos.sh | bash
```

Ajouter ` -s -- --native` après `bash` pour la fenêtre native (macOS 12+), ou ` -s -- --legacy`
pour l'édition figée.

## Premier lancement : l'app n'est pas signée

Tous les cas, pas à pas : **[FAQ](https://github.com/1e1/epsilon-updater/blob/main/FAQ.md)**.

Le projet n'a pas de compte développeur payant : macOS et Windows affichent un avertissement
**la première fois seulement**.

- **macOS 12 à 14** : dans le Finder, **clic droit (ou Ctrl-clic) sur l'app → Ouvrir**, puis
  **Ouvrir** dans la fenêtre qui s'affiche. Un double-clic simple ne propose pas ce bouton.
- **macOS 15 et plus** : double-cliquer une fois, fermer l'alerte, puis **Réglages Système →
  Confidentialité et sécurité → Ouvrir quand même**.
- **Toutes versions de macOS** (Terminal) :
  `xattr -dr com.apple.quarantine "/chemin/vers/NumWorks Updater.app"`
- **Windows** (SmartScreen) : **Informations complémentaires → Exécuter quand même**.
- **Linux** : `chmod +x` sur le fichier, puis le lancer.
