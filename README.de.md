# Status Trio DIY

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · **Deutsch** · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md)

Status Trio DIY ist eine native macOS-App zur Systemüberwachung auf Basis von Status Trio. Der Branch `diy/tech-bold` ersetzt die runde Darstellung in der Menüleiste durch eine kompakte Statusleiste. Akku, Verbindung, Lautstärke oder Hardwaremesswerte lassen sich in der Menüleiste, im Dock oder an beiden Orten anzeigen.

![Drei DIY-Layouts in heller und dunkler Darstellung sowie bei niedrigem Akkustand ohne Verbindung und bei Stummschaltung](screenshots/status-trio-diy-layouts.png)

## Layouts und Messwerte

Unter **Einstellungen → App-Symbol → Allgemeines Erscheinungsbild** lassen sich die drei Layouts hell und dunkel vergleichen. Die Vorschau bietet Normalbetrieb, Laden, Stummschaltung und niedrigen Akkustand ohne Verbindung, ohne den Zustand des Macs zu ändern.

| Layout | Darstellung |
| --- | --- |
| **Kompakte Zeile** | Akku, Verbindung und rechte Anzeige stehen ohne Umrandung nebeneinander. |
| **Dreierleiste** | Eine Kapsel fasst alle drei Anzeigen zusammen; feine Linien trennen sie. |
| **Zwei Verbindungskapseln** | Eine Kapsel für den Akku, eine für Verbindung und rechte Anzeige. Wenn verfügbar, erscheint das WLAN-Frequenzband oder die LAN-Kennung. |

- **Oberer Bogen:** Mac-Akku, AirPods-Akku oder Hardwaremesswert. AirPods-Daten hängen vom Gerät und der Berechtigung ab; für fehlende Daten ist eine Ersatzanzeige wählbar.
- **Mittleres Symbol:** Netzwerk, Bluetooth-Gerät, aktuelle Eingabequelle, Akkustand, Leistung in Watt oder Ladestatus.
- **Untere Anzeige:** Lautstärke, WLAN, Akku, ein eigener Hardwaremesswert oder ausgeblendet. Zur Wahl stehen vier Punkte, ein waagerechter oder ein senkrechter Balken. Eigene Messwerte erscheinen mit Wert, Einheit und Anzeige, ohne zusätzliches Symbol. **Messwertgröße** stellt die Schrift auf 85–120 % ein.
- **Erscheinungsbild:** Symbolgröße und Strichstärke sind einstellbar. Die Ladeanimation mit Blitz lässt sich für Menüleiste und Dock getrennt aktivieren.

Ein Klick öffnet das Statuspanel mit Akkudetails, Energiefluss, Netzwerk, Bluetooth, Audio, Helligkeit und Hardwaremesswerten. Wenn verfügbar, erscheinen der Speicherdruck in Prozent und eine App-Energieübersicht für die letzten 60 Sekunden mit GPU-Zuordnung. Die lokale IP-Adresse ist ohne Standortfreigabe sichtbar; der WLAN-Name kann sie weiterhin erfordern.

## Hauptsymbol-Position

Einstellungen → App-Symbol → Hauptsymbol → Darstellung → **Hauptsymbol-Position** legt fest, was die Menüleisten-Position zeigt, die sonst das Hauptsymbol enthält: das Hauptsymbol (Standard), nichts, oder einen deiner Ringe als Ersatz.

- **Ausgeblendet** entfernt die Position, ohne klick- oder fokussierbare Lücke; die übrigen Ringe behalten Position, Reihenfolge und Schalter.
- **Ein Ring** zeichnet seine Szene an dieser Position, während der Ring sein eigenes Element behält – ein bereits deaktivierter Ring kann einspringen.
- Wird der Ring gelöscht oder wieder zu Text, fällt die Position auf das Hauptsymbol zurück; „Ausgeblendet“ fällt nie zurück.

## Lokalen DIY-Build installieren

Das geprüfte lokale Paket ist **1.13.1 (Build 138) für Apple Silicon**. Öffne `Status-Trio-DIY-1.13.1-138-arm64.dmg` und ziehe **Status Trio DIY.app** nach **Programme**. Die Bundle-ID `local.statustrio.diy.status-strip` unterscheidet sich vom Original.

- Das Paket ist Ad-hoc-signiert und nicht von Apple notarisiert. Energieoptionen, die den privilegierten Helfer benötigen, funktionieren mit dieser Signatur nicht.
- Das DIY-Paket deaktiviert automatische Upstream-Updates und Produktionstelemetrie. Homebrew und die offiziellen Releases installieren das Original, nicht DIY.
- Das Bereitstellungsziel ist macOS 13; das wurde am Binary geprüft. Ein Laufzeittest unter Ventura steht noch aus.
- Download: [Gitee-Releases](https://gitee.com/sidney_admin/status-trio-diy/releases) · [GitHub Releases](https://github.com/sunhaixin06/status-trio/releases)

## Bauen und prüfen

Benötigt werden Swift 6 und das macOS-SDK 26 oder neuer. Für einen erstmaligen Build des Hilfsprogramms für den Telefonakku sind `autoconf`, `automake`, `libtool` und `pkg-config` nötig; siehe [Build-Hinweise](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md).

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
# Gitee mirror: git clone --branch diy/tech-bold https://gitee.com/sidney_admin/status-trio-diy.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 138 ./dist/diy
```

Das Skript baut für die Architektur des Macs, startet oder installiert die App aber nicht und veröffentlicht nichts. Die Buildnummer muss über der Basisnummer in `Support/Info.plist` liegen. Existiert die DMG schon, verwende eine andere Buildnummer oder ein anderes Ausgabeverzeichnis. Für reine Dokumentationsänderungen: `bash scripts/verify-local.sh docs`.

Build 138 integriert das Upstream-`main` (`8623e5ea8`) Datei für Datei in `diy/tech-bold` und behält den DIY-Statusstreifen statt den Branch zu ersetzen. Alle 5304 Swift-Tests, `verify-local.sh full`, der Release-Build, die Paketverträge und die schreibgeschützte DMG-Prüfung waren erfolgreich. Sichtbare Oberfläche und physische Geräte wurden nicht getestet. `scripts/release-gitee.sh` paketiert, pusht zu beiden Mirrors und veröffentlicht ein Gitee-Release in einem Schritt; das Token kommt aus `GITEE_TOKEN`.

## Upstream-Projekt und Lizenz

Das ursprüngliche Status Trio stammt von [lingyired](https://github.com/lingyired). Offizielle Releases und ältere Screenshots gehören zum [Upstream-Projekt](https://github.com/lingyired/status-trio).

Copyright 2026 lingyired. [Apache-2.0](LICENSE); siehe [NOTICE](NOTICE) und [Lizenzen von Drittanbietern](docs/legal/third-party-licenses.md).
