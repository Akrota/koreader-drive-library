# Changelog – Drive Library

*Deutsche Fassung weiter unten.*

## 0.6.0-beta.2 (pre-release)
- **Fixed: no USB connection to the PC while a backup was running.** The plugin's background job kept running after KOReader had closed for the USB connection and kept the storage busy (message: `luajit`). It is now stopped when KOReader exits, and no automatic backup starts while KOReader's USB question is open. An interrupted backup is made up later.
- **Fixed: Wi-Fi came back on after you had switched it off.** Automatic backups no longer switch it on in that case.
- **Fixed: the settings backup could contain sign-in data of other plugins** that store it in KOReader's settings file (for example Readest or KOReader's progress sync). It is now removed before uploading where recognised. When restoring, the sign-ins on the device stay, also with older backups.
- An interrupted settings backup no longer shows up in the list of backups to restore.

## 0.6.0-beta.1 (pre-release)
- **Back up new books to Drive without deleting them** (setting: off / while charging / on Wi-Fi, off by default). Books that are not in Drive yet are uploaded quietly in the background, with their `.sdr` folder. They stay on the device. If Drive already has a different file with the same name, nothing is overwritten.
- **Back up settings** (off / daily / weekly, only while charging): KOReader's settings, reading statistics, history, gestures, collections and more go to `KOReader Library/.KOReader-Backup/<date>/`. The last 5 stay, older ones go to the Drive trash. Wi-Fi passwords and the Drive sign-in are not included (sign-ins of other plugins: see beta.2).
- **Restore settings from Drive:** in the settings backup menu, "Restore a backup from Drive …" lists the saved backups. Pick one, and the plugin downloads it and restarts KOReader. The files are put in place only after KOReader has saved everything on exit, so nothing gets overwritten again. Your current settings are set aside on the device first, and "Go back to the settings before the restore" brings them back. Only the backed-up files are restored (never Wi-Fi passwords or the Drive sign-in), and the plugin's own settings stay as they are.
- **Rename and move, device and Drive stay the same.** In the cloud view long-press a book or folder → "Rename" or "Move …". Drive changes first, then the device (with reading progress). The other way round works too: rename or move something in KOReader's file manager and Drive follows, later if there is no Wi-Fi.
## 0.5.4
- If no KOReader home folder is set, the plugin now uses the device's default folder (as KOReader does) instead of a Kobo-only path.
- README: easier setup guide, and a note on which folder is used as the local library.

## 0.5.3
- **The default folder in Drive is now called `KOReader Library`** (before: `Kobo Bibliothek`), so it also fits English users and other devices. If you already use another folder, set it under Settings → "Folder in Drive".

## 0.5.2
- Preloading the next volume failed if the background job could not start right after Wi-Fi was switched on. There is now a second attempt after 3 s and another preload attempt after 2 minutes (at most 3 per book).

## 0.5.1
- Fixed a crash when closing a comic: helper files now live in a subfolder of `cache/` (`cache/drivelibrary/`), because KOReader's page cache trips over deleted files directly in `cache/`.

## 0.5
- Jobs (download, upload) run as a separate small process (`gdl_worker.lua`) instead of a fork of KOReader. This needs far less memory (measured: at most 6 MB) and prevents crashes with large comics. Upload in 2 MB pieces.
- Options (off by default): preload the next volume in the background, move finished volumes to the cloud automatically, back up the `.sdr` folder on close.

## 0.4 and earlier
- Selection mode, cloud view, moving to the cloud with a checksum, the `.sdr` folder goes to Drive as well.

---

# Deutsch

## 0.6.0-beta.2 (Vorabversion)
- **Behoben: keine USB-Verbindung zum PC, während eine Sicherung lief.** Der Hintergrund-Auftrag des Plugins lief weiter, nachdem KOReader sich für die USB-Verbindung beendet hatte, und hielt den Speicher belegt (Meldung: `luajit`). Er wird jetzt beendet, wenn KOReader sich beendet, und solange KOReaders USB-Frage offen ist, startet keine automatische Sicherung. Eine unterbrochene Sicherung wird später nachgeholt.
- **Behoben: Das WLAN ging wieder an, nachdem man es ausgeschaltet hatte.** Automatische Sicherungen schalten es dann nicht mehr ein.
- **Behoben: In der Einstellungs-Sicherung konnten Anmeldedaten anderer Plugins stehen,** die sie in KOReaders Einstellungsdatei ablegen (zum Beispiel Readest oder KOReaders Lesestand-Abgleich). Sie werden jetzt vor dem Hochladen entfernt, soweit das Plugin sie erkennt. Beim Zurückspielen bleiben die Anmeldungen auf dem Gerät, auch bei älteren Ständen.
- Eine unterbrochene Einstellungs-Sicherung erscheint nicht mehr in der Liste zum Zurückspielen.

## 0.6.0-beta.1 (Vorabversion)
- **Neue Bücher in Drive sichern, ohne sie zu löschen** (Einstellung: aus / beim Laden / bei WLAN, ab Werk aus). Bücher, die noch nicht in Drive liegen, werden still im Hintergrund hochgeladen, samt `.sdr`-Ordner. Sie bleiben auf dem Gerät. Liegt in Drive schon eine andere Datei mit demselben Namen, wird nichts überschrieben.
- **Einstellungen sichern** (aus / täglich / wöchentlich, nur am Ladekabel): KOReaders Einstellungen, Lesestatistik, Verlauf, Gesten, Sammlungen und mehr kommen nach `KOReader Library/.KOReader-Backup/<Datum>/`. Die letzten 5 bleiben, ältere kommen in den Drive-Papierkorb. WLAN-Passwörter und die Drive-Anmeldung sind nicht dabei (Anmeldungen anderer Plugins: siehe beta.2).
- **Einstellungen aus Drive zurückspielen:** Im Menü der Einstellungs-Sicherung zeigt „Gesicherten Stand aus Drive laden …“ die gesicherten Stände. Einen wählen, das Plugin lädt ihn herunter und startet KOReader neu. Eingesetzt werden die Dateien erst, nachdem KOReader beim Beenden alles gespeichert hat, so wird nichts gleich wieder überschrieben. Der jetzige Stand wird vorher auf dem Gerät beiseitegelegt, „Stand vor dem Zurückspielen wiederherstellen“ holt ihn zurück. Zurückgespielt werden nur die gesicherten Dateien (nie WLAN-Passwörter oder die Drive-Anmeldung), die Einstellungen des Plugins selbst bleiben, wie sie sind.
- **Umbenennen und Verschieben, Gerät und Drive bleiben gleich.** In der Cloud-Ansicht lang auf ein Buch oder einen Ordner drücken → „Umbenennen“ oder „Verschieben …“. Erst ändert sich Drive, dann das Gerät (mit Lesestand). Umgekehrt geht es auch: Im Dateimanager von KOReader etwas umbenennen oder verschieben, Drive macht es nach, ohne WLAN später.

## 0.5.4
- Ist in KOReader kein Home-Ordner eingestellt, nimmt das Plugin jetzt den Standardordner des Geräts (wie KOReader) statt eines Pfads, den es nur auf dem Kobo gibt.
- README: einfachere Einrichtungs-Anleitung und ein Hinweis, welcher Ordner die lokale Bibliothek ist.

## 0.5.3
- **Der Standardordner in Drive heißt jetzt `KOReader Library`** (vorher `Kobo Bibliothek`), damit er auch für englische Nutzer und andere Geräte passt. Wer schon einen anderen Ordner benutzt, stellt ihn unter Einstellungen → „Ordner in Drive“ ein.

## 0.5.2
- Das Vorladen des nächsten Bands scheiterte, wenn der Hintergrund-Auftrag direkt nach dem Einschalten des WLANs nicht starten konnte. Jetzt gibt es einen zweiten Versuch nach 3 s und einen weiteren Vorlade-Versuch nach 2 Minuten (höchstens 3 pro Buch).

## 0.5.1
- Absturz beim Schließen eines Comics behoben: Hilfsdateien liegen jetzt in einem Unterordner von `cache/` (`cache/drivelibrary/`), weil KOReaders Seiten-Zwischenspeicher über gelöschte Dateien direkt in `cache/` stolpert.

## 0.5
- Aufträge (Laden, Hochladen) laufen als eigener kleiner Prozess (`gdl_worker.lua`) statt als Abzweig von KOReader. Das braucht deutlich weniger Arbeitsspeicher (gemessen höchstens 6 MB) und verhindert Abstürze bei großen Comics. Hochladen in 2-MB-Stücken.
- Optionen (ab Werk aus): nächsten Band im Hintergrund vorladen, gelesene Bände automatisch auslagern, `.sdr` beim Schließen sichern.

## 0.4 und früher
- Auswahl-Modus, Cloud-Ansicht, Auslagern mit Prüfsumme, `.sdr` geht mit nach Drive.
