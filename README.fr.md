# Status Trio DIY

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · **Français** · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md)

Status Trio DIY est une application native de suivi de l’état de macOS, fondée sur Status Trio. La branche `diy/tech-bold` remplace la disposition circulaire par une barre compacte. Elle affiche la batterie, la connexion, le volume ou des mesures matérielles dans la barre des menus, dans le Dock ou dans les deux.

![Les trois dispositions DIY en mode clair, sombre, batterie faible hors ligne et son coupé](screenshots/status-trio-diy-layouts.png)

## Dispositions et mesures

Dans **Réglages → Icône de l’app → Apparence générale**, comparez les trois dispositions en mode clair et sombre. L’aperçu simule l’état normal, la charge, le son coupé et la batterie faible hors ligne sans modifier l’état du Mac.

| Disposition | Affichage |
| --- | --- |
| **Ligne compacte** | Batterie, connexion et indicateur de droite sont alignés sans contour. |
| **Trois cellules** | Une capsule regroupe les trois mesures, séparées par de fins traits. |
| **Deux capsules de connexion** | La batterie a sa propre capsule. La connexion et l’indicateur de droite partagent l’autre, avec la bande Wi-Fi ou la mention LAN lorsqu’elle est disponible. |

- **Arc supérieur :** batterie du Mac, batterie des AirPods ou mesure matérielle. La lecture des AirPods dépend de l’appareil et de l’autorisation ; une autre source peut prendre le relais.
- **Icône centrale :** réseau, appareil Bluetooth, source de saisie active, pourcentage de batterie, puissance en watts ou état de charge.
- **Indicateur inférieur :** volume, Wi-Fi, batterie, mesure matérielle personnalisée ou indicateur masqué. Il peut prendre la forme de quatre points, d’une barre horizontale ou verticale. Les mesures personnalisées affichent la valeur et l’unité avec la jauge, sans pictogramme supplémentaire. **Taille de la valeur** règle le texte de 85 à 120 %.
- **Apparence :** réglez la taille de l’icône et l’épaisseur de la jauge. L’animation de l’éclair de charge s’active séparément pour la barre des menus et le Dock.

Cliquez sur l’icône pour ouvrir le panneau : batterie et flux d’alimentation, réseau, Bluetooth, audio, luminosité et suivi du matériel. Cette version ajoute le pourcentage de pression mémoire lorsqu’il est disponible, le classement énergétique des apps sur 60 secondes (avec attribution GPU si elle est disponible) et l’adresse IP locale sans autorisation de localisation. Le nom du réseau Wi-Fi peut toujours nécessiter cette autorisation.

## Installer la version DIY locale

Le paquet local vérifié est **1.12.0 (build 121) pour Apple Silicon**. Ouvrez `Status-Trio-DIY-1.12.0-121-arm64.dmg` et faites glisser **Status Trio DIY.app** dans **Applications**. Son identifiant `local.statustrio.diy.status-strip` est distinct de celui de l’app d’origine.

- Le paquet a une signature ad hoc et n’est pas notarié par Apple. Les réglages d’alimentation qui nécessitent l’assistant privilégié ne fonctionnent pas avec cette signature.
- Le paquet DIY désactive les mises à jour automatiques du projet amont et la télémétrie de production. Homebrew et les versions officielles installent Status Trio, pas DIY.
- La cible de déploiement macOS 13 a été vérifiée dans le binaire. L’exécution sous Ventura n’a pas encore été testée.

## Compiler et vérifier

Utilisez Swift 6 et le SDK macOS 26 ou ultérieur. Pour compiler l’assistant de batterie du téléphone à partir des sources, installez `autoconf`, `automake`, `libtool` et `pkg-config` ; voir les [instructions de compilation](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md).

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 121 ./dist/diy
```

Le script génère un paquet pour l’architecture du Mac sans lancer, installer ni publier l’application. Choisissez un numéro supérieur à celui de `Support/Info.plist`. Si le DMG existe déjà, changez de numéro ou de dossier de sortie. Pour la documentation seule, lancez `bash scripts/verify-local.sh docs`.

Le build 121 intègre le `main` amont (`bfd2653`) dans `diy/tech-bold` fichier par fichier, en conservant la bande d’état DIY au lieu de remplacer la branche. Les 1444 tests Swift, `verify-local.sh full`, la compilation Release, les contrats du paquet et le montage du DMG en lecture seule ont réussi. L’interface visible et les accessoires physiques n’ont pas été testés.

## Projet d’origine et licence

Status Trio a été créé par [lingyired](https://github.com/lingyired). Les versions officielles et les anciennes captures concernent le [projet d’origine](https://github.com/lingyired/status-trio).

Copyright 2026 lingyired. Licence [Apache-2.0](LICENSE) ; voir [NOTICE](NOTICE) et les [licences tierces](docs/legal/third-party-licenses.md).
