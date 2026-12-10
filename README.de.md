<div align="center">

<img src="docs/icon.svg" width="112" alt="">

# Drive-Bibliothek für KOReader

**Dein Google Drive als Cloud-Bibliothek auf dem E-Reader.**<br>
Bücher und Comics auslagern und mit einem Tipp zurückholen.

![KOReader plugin](https://img.shields.io/badge/KOReader-plugin-2f6f4f) ![Version](https://img.shields.io/github/v/release/Akrota/koreader-drive-library?label=version&color=1f6feb) ![Downloads](https://img.shields.io/github/downloads/Akrota/koreader-drive-library/total?label=downloads&color=2ea043) ![License](https://img.shields.io/badge/license-MIT-8b949e)

<a href="https://github.com/Akrota/koreader-drive-library/releases/latest/download/drivelibrary.koplugin.zip"><img src="docs/download-de.svg" height="46" alt="ZIP herunterladen"></a>

[**Installieren**](#installieren) · [**Einrichtung**](#einrichtung-einmalig) · [**Beta testen (0.6.0)**](https://github.com/Akrota/koreader-drive-library/releases/tag/v0.6.0-beta.2) · [**Problem melden**](../../issues) · [**English**](README.md)

</div>

---

## Was es macht

- **Schafft Platz.** Das Buch geht nach Drive, wird geprüft und erst dann vom Gerät gelöscht.
- **Mit einem Tipp zurück.** Deinen Drive-Ordner direkt auf dem E-Reader durchblättern.
- **Merkt sich deine Stelle.** Lesestand, Notizen und eigene Titel kommen mit dem Buch zurück.
- **Lädt den nächsten Band.** Auf Wunsch, im Hintergrund.
- **Deutsch und Englisch:** das Plugin richtet sich nach der Sprache von KOReader.

<div align="center">

<table>
<tr><td align="center" valign="top" width="33%"><img src="docs/screenshots/cloud-select.png" width="260" alt="Auswahl-Modus: Ausgewählte herunterladen"><br><sub>Auswahl-Modus: Ausgewählte herunterladen</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/offload-confirm.png" width="260" alt="Rückfrage vor dem Auslagern eines Buchs"><br><sub>Rückfrage vor dem Auslagern eines Buchs</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/menu.png" width="260" alt="Menü der Drive-Bibliothek"><br><sub>Menü der Drive-Bibliothek</sub></td></tr>
</table>

<sub>Die Bilder zeigen die englische Oberfläche. In einem deutschen KOReader sind die Texte deutsch.</sub>

</div>

<details>
<summary><b>Alle Funktionen im Detail</b></summary>

- **In Cloud auslagern:** Lang auf ein Buch oder einen Ordner drücken. Das Plugin lädt die Datei hoch, falls sie noch fehlt, vergleicht die Prüfsumme und löscht sie erst danach vom Gerät.
- **Cloud-Bibliothek:** Werkzeuge → Drive-Bibliothek. Zeigt den Drive-Ordner und bei jedem Buch, ob es nur in der Cloud (☁) oder auch auf dem Gerät (✓) liegt. Antippen lädt es herunter oder öffnet es.
- **Mehrere auf einmal:** Im Auswahl-Modus Bücher markieren, dann Werkzeuge → Drive-Bibliothek → „Ausgewählte auslagern“ oder die Geste dafür.
- **Optional:** Nach dem Schließen eines fertig gelesenen Buchs fragen, ob es ausgelagert werden soll.
- **Umbenennen und verschieben:** In der Cloud-Bibliothek lang auf ein Buch oder einen Ordner drücken → „Umbenennen“ oder „Verschieben …“. Das Gerät folgt. Benennst du im Dateimanager von KOReader etwas in deiner Bibliothek um oder verschiebst es, macht Drive es nach (ohne WLAN später).
- **Neue Bücher sichern (optional):** Bücher, die noch nicht in Drive liegen, werden beim Laden oder bei WLAN im Hintergrund hochgeladen, ohne sie vom Gerät zu löschen.
- **Einstellungen sichern (optional):** Täglich oder wöchentlich am Ladekabel kommen KOReaders Einstellungen, Lesestatistik, Verlauf, Gesten und Sammlungen in den Ordner `.KOReader-Backup` in Drive. Die letzten 5 Stände bleiben. WLAN-Passwörter und die Drive-Anmeldung bleiben auf dem Gerät. Anmeldungen, Passwörter und API-Schlüssel, die andere Plugins in KOReaders Einstellungen ablegen, werden vor dem Hochladen entfernt, soweit das Plugin sie erkennt. Zurückspielen: unter „Gesicherten Stand aus Drive laden …“ einen Stand wählen, KOReader startet neu und setzt ihn ein. Der jetzige Stand wird vorher beiseitegelegt, du kannst also zurück.

*Umbenennen und Verschieben, neue Bücher sichern sowie Einstellungen sichern und zurückspielen sind neu in 0.6.0, zurzeit eine Vorabversion zum Testen. Die stabile Version ist 0.5.4.*

Deine **lokale Bibliothek** ist dein KOReader-Home-Ordner, also der Ordner, in dem deine Bücher liegen. Unter Einstellungen → „Lokale Bibliothek“ kannst du einen anderen wählen.

Der Ordner in Drive heißt standardmäßig `KOReader Library`. Seine Unterordner entsprechen denen der lokalen Bibliothek. Lädst du am PC selbst hoch, nimm dieselben Ordnernamen, dann erkennt das Plugin die Dateien und lädt sie nicht doppelt hoch.

</details>

<details>
<summary><b>Weitere Bildschirmfotos</b></summary>

<table>
<tr><td align="center" valign="top" width="33%"><img src="docs/screenshots/not-signed-in.png" width="260" alt="Meldung, solange die Anmeldung fehlt"><br><sub>Meldung, solange die Anmeldung fehlt</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/how-it-works.png" width="260" alt="Hilfetext zu Herunterladen, Auslagern und Hintergrund-Aufträgen"><br><sub>Hilfetext zu Herunterladen, Auslagern und Hintergrund-Aufträgen</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/cloud-library.png" width="260" alt="Cloud-Bibliothek: der Drive-Ordner"><br><sub>Cloud-Bibliothek: der Drive-Ordner</sub></td></tr>
<tr><td align="center" valign="top" width="33%"><img src="docs/screenshots/cloud-folder.png" width="260" alt="Eine Reihe: auf dem Gerät (Haken) oder nur in der Cloud (Wolke)"><br><sub>Eine Reihe: auf dem Gerät (Haken) oder nur in der Cloud (Wolke)</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/progress.png" width="260" alt="Statuszeile beim Hochladen"><br><sub>Statuszeile beim Hochladen</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/settings.png" width="260" alt="Einstellungen"><br><sub>Einstellungen</sub></td></tr>
<tr><td align="center" valign="top" width="33%"><img src="docs/screenshots/preload-menu.png" width="260" alt="Nächsten Band vorladen: aus, 1, 2"><br><sub>Nächsten Band vorladen: aus, 1, 2</sub></td></tr>
</table>

</details>

## Wichtig zu wissen

- **Der `.sdr`-Ordner (Lesestand, eigene Titel, Notizen) geht beim Auslagern mit nach Drive** und bleibt zusätzlich als Sicherheitskopie in `.adds/koreader/drivelibrary/sdr/`. In der Bibliothek bleibt nichts zurück, leere Ordner verschwinden. Beim Herunterladen kommt die `.sdr` zurück; eine vorhandene `.sdr` wird nie überschrieben.
- **Ausgelagerte Bücher fehlen in Bibliothek und Reihen**, bis du sie wieder herunterlädst.
- **Es wird nie etwas überschrieben.** Liegt in Drive eine andere Datei mit demselben Namen, bleibt die lokale Datei liegen und du bekommst eine Meldung.
- **Das Plugin braucht vollen Zugriff auf dein Drive**, sonst sieht es keine Dateien, die du im Browser hochlädst. Es arbeitet nur im gewählten Ordner, das stellt aber nur der Code des Plugins sicher, nicht Google. Geht das Gerät verloren: Zugriff unter myaccount.google.com/permissions entziehen.

## Installieren

1. [**ZIP herunterladen**](https://github.com/Akrota/koreader-drive-library/releases/latest/download/drivelibrary.koplugin.zip) und entpacken. Ältere Versionen stehen unter [Releases](../../releases).
2. Den Ordner **`drivelibrary.koplugin`** nach `koreader/plugins/` kopieren (auf dem Kobo zum Beispiel `.adds/koreader/plugins/`).
3. KOReader neu starten und die Einrichtung unten durchgehen.

## Einrichtung (einmalig)

Das machst du nur einmal, am Computer, in etwa 10 bis 15 Minuten. Am Ende kopierst du **zwei kleine Dateien** auf den E-Reader. Klappe die drei Teile nacheinander auf:

| Teil | Du bekommst |
| --- | --- |
| 1. Eigenes Google-Projekt anlegen | `client_id.json` |
| 2. Zugriff auf dein Drive erlauben | `refresh_token.txt` |
| 3. Beide Dateien auf den E-Reader kopieren | fertig |

Alles ist kostenlos. Das Projekt gehört dir, also bekommt niemand sonst Zugriff auf dein Drive.

> Die Links führen direkt zur richtigen Seite, du musst keine Menüs durchsuchen. Prüfe jedes Mal, dass oben auf der Seite das Projekt **KOReader Drive** ausgewählt ist.

<details>
<summary><b>Teil 1: Google-Projekt anlegen</b> (du bekommst <code>client_id.json</code>)</summary>

Melde dich mit dem Google-Konto an, dessen Drive du benutzen willst.

**1. Neues Projekt**
- [console.cloud.google.com/projectcreate](https://console.cloud.google.com/projectcreate) öffnen
- **Projektname:** `KOReader Drive` → **Erstellen**
- **Wichtig:** Google bleibt danach in deinem vorherigen Projekt. In der Benachrichtigung (Glocke oben rechts) auf **Projekt auswählen** klicken oder oben in der Projektliste `KOReader Drive` wählen. Ab jetzt muss es dort ausgewählt sein.

**2. Google Drive einschalten**
- [Seite der Google Drive API](https://console.cloud.google.com/apis/library/drive.googleapis.com) öffnen
- **Aktivieren**

**3. App beschreiben**
- [Google Auth Platform](https://console.cloud.google.com/auth/overview) öffnen → **Erste Schritte**
- **App-Information:** bei **Anwendungsname** `KOReader Drive` eintippen, bei **Nutzersupport-E-Mail** deine E-Mail aus der Liste wählen → **Weiter**
- **Zielgruppe:** **Extern** → **Weiter**
- **Kontaktdaten:** deine E-Mail-Adresse eintippen und Enter drücken → **Weiter**
- **Fertig:** der Richtlinie zu Nutzerdaten zustimmen → **Weiter** → **Erstellen**

**4. App veröffentlichen**
- Zuerst [Branding](https://console.cloud.google.com/auth/branding) öffnen und zu **Anwendungsdomain** scrollen:
  - **Startseite der Anwendung** und **Link zur Datenschutzerklärung der Anwendung:** die Adresse einer öffentlichen eigenen Seite, zum Beispiel dein GitHub-Profil `https://github.com/deinname`. Zweimal dieselbe Adresse reicht. Den Inhalt prüft Google nicht.
  - **Autorisierte Domains** → **Domain hinzufügen:** nur die Domain dieser Adresse, ohne `https://` und ohne den Rest, zum Beispiel `github.com`
  - **Speichern**
- Dann [Zielgruppe](https://console.cloud.google.com/auth/audience) öffnen → **App veröffentlichen** → im Fenster „In Produktion übertragen?“ bestätigen
- Der Veröffentlichungsstatus ist jetzt **In Produktion**

> Nicht auslassen. Im Status „Test“ läuft deine Anmeldung nach 7 Tagen ab. Für den eigenen Gebrauch muss Google die App nicht prüfen, du siehst beim Anmelden nur eine Warnung (Schritt 7).

**5. Erste Datei erzeugen**
- [Clients](https://console.cloud.google.com/auth/clients) öffnen → **Client erstellen**
- **Anwendungstyp:** **Webanwendung**
- Unter **Autorisierte Weiterleitungs-URIs** → **URI hinzufügen**, genau diese Adresse einfügen:
  ```
  https://developers.google.com/oauthplayground
  ```
- **Erstellen**
- Im Fenster „OAuth-Client erstellt“: **JSON herunterladen**, dann **OK**. Den geheimen Schlüssel zeigt Google nur dieses eine Mal.
- Die heruntergeladene Datei heißt `client_secret_….json`. In `client_id.json` umbenennen.

</details>

<details>
<summary><b>Teil 2: Zugriff auf dein Drive erlauben</b> (du bekommst <code>refresh_token.txt</code>)</summary>

Dafür gibt es das Google-Werkzeug „OAuth 2.0 Playground“ (nur auf Englisch). Bis die Änderung aus Schritt 5 wirkt, kann es 5 Minuten (selten einige Stunden) dauern.

**6. Eigenen Client eintragen**
- [developers.google.com/oauthplayground](https://developers.google.com/oauthplayground) öffnen
- **Zahnrad** (oben rechts) → Haken bei **Use your own OAuth credentials**
- **OAuth Client ID** und **OAuth Client secret** ausfüllen. Beides steht in deiner `client_id.json` (mit einem Texteditor öffnen, alles steht in einer langen Zeile): der Text in Anführungszeichen nach `"client_id":` (endet auf `.apps.googleusercontent.com`) und nach `"client_secret":` (beginnt mit `GOCSPX-`).
  Steht in der Datei zum Beispiel
  ```
  "client_id":"123-abc.apps.googleusercontent.com"
  ```
  dann fügst du nur `123-abc.apps.googleusercontent.com` ein, ohne Anführungszeichen. Beim Secret genauso. Dann **Close**.

**7. Zugriff erlauben**
- Links unter der langen Liste der APIs in das Feld **Input your own scopes** einfügen:
  ```
  https://www.googleapis.com/auth/drive
  ```
- **Authorize APIs**, dein Konto wählen. Eventuell will Google bestätigen, dass du es bist, zum Beispiel auf dem Handy.
- Google warnt **„Google hat diese App nicht überprüft“**. Das ist normal, es ist deine eigene App: **Erweitert** → **KOReader Drive öffnen (unsicher)**
- Auf der nächsten Seite möchte die App auf deine Google-Drive-Dateien zugreifen → **Weiter**

**8. Zweite Datei erzeugen**
- **Exchange authorization code for tokens**
- Der Playground springt danach zu „Step 3“. Auf **Step 2** klicken, dann siehst du das Feld **Refresh token** (beginnt mit `1//`). Er steht auch rechts als `"refresh_token"`.
- In das Feld **Refresh token** klicken, alles markieren (Strg+A, am Mac Cmd+A) und kopieren. Nur diesen, nicht den Access token darunter.
- Einen Texteditor öffnen (Windows: Editor; Mac: TextEdit, dann Format → In reinen Text umwandeln), einfügen und als `refresh_token.txt` speichern: nur der Token, in einer Zeile, sonst nichts.

</details>

<details>
<summary><b>Teil 3: Auf den E-Reader kopieren und testen</b></summary>

**9. Beide Dateien in einen neuen Ordner `drivelibrary`** im KOReader-Ordner legen. Dazu den E-Reader per USB-Kabel mit dem Computer verbinden. Auf dem Kobo ist der KOReader-Ordner `.adds/koreader/`. Der Ordner `.adds` ist versteckt: unter Windows Ansicht → Einblenden → Ausgeblendete Elemente, am Mac im Finder Cmd + Shift + . drücken.

```
koreader/
├── drivelibrary/                ← diesen Ordner anlegen
│   ├── client_id.json
│   └── refresh_token.txt
└── plugins/
    └── drivelibrary.koplugin/   ← das Plugin (siehe Installation)
```

Die zwei Dateien gehören **nicht** in den Plugin-Ordner.

**10. Ausprobieren**
- KOReader neu starten und WLAN verbinden
- Werkzeuge → **Drive-Bibliothek** → **Einstellungen** → **Anmeldung prüfen**
- Der Ordner `KOReader Library` wird jetzt in deinem Drive angelegt, falls er fehlt. Fertig!

</details>

<details>
<summary><b>Etwas klappt nicht?</b></summary>

| Problem | Lösung |
| --- | --- |
| **App veröffentlichen** ist ausgegraut | Die Felder auf der Branding-Seite fehlen oder sind nicht gespeichert (Schritt 4). |
| „Noch nicht angemeldet“ | Ordnername, beide Dateinamen und den Ort prüfen (nicht im Plugin-Ordner). Unter Windows darf die Datei nicht `refresh_token.txt.txt` heißen. |
| `redirect_uri_mismatch` im Playground | Die Adresse aus Schritt 5 fehlt, hat einen Tippfehler oder wirkt noch nicht. Kurz warten. |
| Fenster geschlossen, ohne die JSON-Datei zu laden | Einen neuen Client erstellen (Schritt 5). |
| Geht nach 7 Tagen nicht mehr | Die App wurde nicht veröffentlicht (Schritt 4). Veröffentlichen, dann Schritt 6 bis 8 wiederholen. |
| Geht nach Monaten ohne Benutzung nicht mehr | Unbenutzter Zugang läuft nach 6 Monaten ab. Schritt 6 bis 8 wiederholen und `refresh_token.txt` ersetzen. |

</details>

<details>
<summary><b>Bild-Anleitung Schritt für Schritt</b> (dieselben Schritte, mit Bildschirmfotos)</summary>

Die Bilder zeigen die englischen Google-Seiten. Persönliche Daten sind verdeckt. Google ändert diese Seiten ab und zu, bei dir können sie also etwas anders aussehen.

Auf den Bildern heißen Projekt und App `KOReader Drive Test`. Nimm für deins `KOReader Drive`. Melde dich mit dem Google-Konto an, dessen Drive du benutzen willst, und prüfe jedes Mal, dass oben auf der Seite das Projekt **KOReader Drive** ausgewählt ist.

**1. Schritt 1:** [Neues Projekt](https://console.cloud.google.com/projectcreate) öffnen: bei **Projektname** `KOReader Drive` eintippen, dann **Erstellen**.

<img src="docs/setup/01-new-project.png" width="480" alt="Schritt 1">

**2. Schritt 1:** Google bleibt im alten Projekt: in der Benachrichtigung (Glocke oben rechts) **Projekt auswählen** klicken oder oben in der Projektliste `KOReader Drive` wählen.

<img src="docs/setup/02-select-project.png" width="480" alt="Schritt 1">

**3. Schritt 2:** [Seite der Google Drive API](https://console.cloud.google.com/apis/library/drive.googleapis.com) öffnen: **Aktivieren**.

<img src="docs/setup/03-enable-drive.png" width="480" alt="Schritt 2">

**4. Schritt 3:** [Google Auth Platform](https://console.cloud.google.com/auth/overview) öffnen: **Erste Schritte**.

<img src="docs/setup/04-get-started.png" width="480" alt="Schritt 3">

**5. Schritt 3:** Bei **Anwendungsname** `KOReader Drive` eintippen, bei **Nutzersupport-E-Mail** deine E-Mail aus der Liste wählen, dann **Weiter**.

<img src="docs/setup/05-app-information.png" width="480" alt="Schritt 3">

**6. Schritt 3:** Zielgruppe **Extern**, dann **Weiter**.

<img src="docs/setup/06-audience.png" width="480" alt="Schritt 3">

**7. Schritt 3:** Deine E-Mail-Adresse eintippen und Enter drücken, dann **Weiter**.

<img src="docs/setup/07-contact-information.png" width="480" alt="Schritt 3">

**8. Schritt 3:** Der Richtlinie zustimmen, **Weiter**, dann **Erstellen**.

<img src="docs/setup/08-finish.png" width="480" alt="Schritt 3">

**9. Schritt 4:** [Branding](https://console.cloud.google.com/auth/branding) öffnen: die Adresse einer eigenen Seite (z. B. dein GitHub-Profil) in beide Link-Felder, unter **Autorisierte Domains** nur ihre Domain (z. B. `github.com`), dann **Speichern**.

<img src="docs/setup/10-branding.png" width="480" alt="Schritt 4">

**10. Schritt 4:** Dann [Zielgruppe](https://console.cloud.google.com/auth/audience) öffnen: **App veröffentlichen**, dann bestätigen.

<img src="docs/setup/11-push-to-production.png" width="480" alt="Schritt 4">

**11. Schritt 4:** Der Status ist jetzt **In Produktion**. Nicht auslassen: Im Status „Test“ würde deine Anmeldung nach 7 Tagen ablaufen.

<img src="docs/setup/12-in-production.png" width="480" alt="Schritt 4">

**12. Schritt 5:** [Clients](https://console.cloud.google.com/auth/clients) öffnen: **Client erstellen**.

<img src="docs/setup/13-clients.png" width="480" alt="Schritt 5">

**13. Schritt 5:** Anwendungstyp **Webanwendung**.

<img src="docs/setup/14-application-type.png" width="480" alt="Schritt 5">

**14. Schritt 5:** Unter **Autorisierte Weiterleitungs-URIs**: **URI hinzufügen**, `https://developers.google.com/oauthplayground` einfügen, dann **Erstellen**.

<img src="docs/setup/15-redirect-uri.png" width="480" alt="Schritt 5">

**15. Schritt 5:** **JSON herunterladen**, dann **OK**. Den Schlüssel zeigt Google nur dieses eine Mal. Die heruntergeladene Datei heißt `client_secret_….json`: in `client_id.json` umbenennen.

<img src="docs/setup/16-client-created.png" width="480" alt="Schritt 5">

**16. Schritt 6:** Die heruntergeladene Datei, im Texteditor geöffnet (in `client_id.json` umbenennen). Du brauchst die zwei markierten Werte: den Text in Anführungszeichen nach `"client_id":` und nach `"client_secret":`, jeweils ohne die Anführungszeichen. Beispiel: Aus `"client_id":"123-abc.apps.googleusercontent.com"` kopierst du nur `123-abc.apps.googleusercontent.com`.

<img src="docs/setup/17-json-file.png" width="480" alt="Schritt 6">

**17. Schritt 6:** [OAuth 2.0 Playground](https://developers.google.com/oauthplayground) öffnen: das **Zahnrad**. Bis der Client aus Schritt 5 wirkt, kann es 5 Minuten (selten einige Stunden) dauern. Kommt später `redirect_uri_mismatch`, kurz warten und noch einmal versuchen.

<img src="docs/setup/18-playground.png" width="480" alt="Schritt 6">

**18. Schritt 6:** Haken bei **Use your own OAuth credentials**. Die Client-ID in **OAuth Client ID** einfügen, das Secret in **OAuth Client secret**, dann **Close**.

<img src="docs/setup/19-own-credentials.png" width="480" alt="Schritt 6">

**19. Schritt 7:** In das Feld unter der Liste (**Input your own scopes**) `https://www.googleapis.com/auth/drive` einfügen, dann **Authorize APIs**.

<img src="docs/setup/20-scope.png" width="480" alt="Schritt 7">

**20. Schritt 7:** Das Konto wählen, dessen Drive du benutzen willst. Eventuell will Google bestätigen, dass du es bist, zum Beispiel auf dem Handy.

<img src="docs/setup/21-choose-account.png" width="480" alt="Schritt 7">

**21. Schritt 7:** „Google hat diese App nicht überprüft“: **Erweitert**.

<img src="docs/setup/22-unverified-warning.png" width="480" alt="Schritt 7">

**22. Schritt 7:** **… öffnen (unsicher)**. Es ist deine eigene App.

<img src="docs/setup/23-unverified-advanced.png" width="480" alt="Schritt 7">

**23. Schritt 7:** Zugriff auf deine Drive-Dateien: **Weiter**.

<img src="docs/setup/24-consent.png" width="480" alt="Schritt 7">

**24. Schritt 8:** **Exchange authorization code for tokens**.

<img src="docs/setup/25-exchange-code.png" width="480" alt="Schritt 8">

**25. Schritt 8:** Der Playground springt zu Step 3, also **Step 2** wieder anklicken. In das Feld **Refresh token** klicken (markiert, beginnt mit `1//`), alles markieren und kopieren. Nur diesen, nicht den Access token darunter.

Dann einen Texteditor öffnen (Windows: Editor; Mac: TextEdit, dann Format → In reinen Text umwandeln), einfügen und die Datei als `refresh_token.txt` speichern: nur der Token, sonst nichts, in einer Zeile. Unter Windows darauf achten, dass sie nicht `refresh_token.txt.txt` heißt.

<img src="docs/setup/26-refresh-token.png" width="480" alt="Schritt 8">

**Letzte Schritte (ohne Bilder):**

**26. Schritt 9:** Beide Dateien in einen neuen Ordner `drivelibrary` im KOReader-Ordner legen. Dazu den E-Reader per USB-Kabel mit dem Computer verbinden. Auf dem Kobo ist der KOReader-Ordner `.adds/koreader/`. Der Ordner `.adds` ist versteckt: unter Windows Ansicht → Einblenden → Ausgeblendete Elemente, am Mac im Finder Cmd + Shift + . drücken.

```
koreader/
├── drivelibrary/                ← diesen Ordner anlegen
│   ├── client_id.json
│   └── refresh_token.txt
└── plugins/
    └── drivelibrary.koplugin/   ← das Plugin (siehe Installation)
```

Die zwei Dateien gehören **nicht** in den Plugin-Ordner.

**27. Schritt 10:** Ausprobieren
- KOReader neu starten und WLAN verbinden
- Werkzeuge → **Drive-Bibliothek** → **Einstellungen** → **Anmeldung prüfen**
- Der Ordner `KOReader Library` wird jetzt in deinem Drive angelegt, falls er fehlt. Fertig!

</details>

<details>
<summary><b>Sicherheit</b></summary>

Die Verbindung zu Google läuft mit geprüftem Zertifikat. `client_id.json` und `refresh_token.txt` sind wie Passwörter: nicht teilen, nicht veröffentlichen.

</details>

## Weitere KOReader-Plugins

<table>
<tr><td><a href="https://github.com/Akrota/koreader-comic-display"><img src="https://raw.githubusercontent.com/Akrota/koreader-comic-display/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-comic-display"><b>Comic Display</b></a><br>Refresh gegen Ghosting, dunkle Ränder und Uhr für Comics</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-comic-levels"><img src="https://raw.githubusercontent.com/Akrota/koreader-comic-levels/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-comic-levels"><b>Levels / Tonwerte</b></a><br>Tonwertkurve für Comics</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-comic-panel-zoom"><img src="https://raw.githubusercontent.com/Akrota/koreader-comic-panel-zoom/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-comic-panel-zoom"><b>Comic Panel Zoom</b></a><br>Panel-für-Panel-Ansicht (Fork von JorgeTheFox)</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-comic-dual-page"><img src="https://raw.githubusercontent.com/Akrota/koreader-comic-dual-page/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-comic-dual-page"><b>Comic Dual Page</b></a><br>Doppelseiten mit Erkennung (Fork von KORComic)</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-cbz-converter"><img src="https://raw.githubusercontent.com/Akrota/koreader-cbz-converter/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-cbz-converter"><b>CBZ Converter</b></a><br>Comics, PDF und EPUB auf dem Gerät in CBZ umwandeln</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-folder-to-series"><img src="https://raw.githubusercontent.com/Akrota/koreader-folder-to-series/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-folder-to-series"><b>Folder to series</b></a><br>Comic-Ordner zu Reihen mit Bandnummern</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-story-recall"><img src="https://raw.githubusercontent.com/Akrota/koreader-story-recall/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-story-recall"><b>Story Recall</b></a><br>Spoilerfreier KI-Rückblick auf Bücher</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-guitar-tab-reader"><img src="https://raw.githubusercontent.com/Akrota/koreader-guitar-tab-reader/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-guitar-tab-reader"><b>Guitar Tab Reader</b></a><br>Gitarren-Tabs und Chords für E-Ink</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-wifi-while-charging"><img src="https://raw.githubusercontent.com/Akrota/koreader-wifi-while-charging/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-wifi-while-charging"><b>Wi-Fi while charging</b></a><br>WLAN anlassen, solange das Gerät lädt</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-zen-page-browser-gesture"><img src="https://raw.githubusercontent.com/Akrota/koreader-zen-page-browser-gesture/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-zen-page-browser-gesture"><b>Zen page browser gesture</b></a><br>Geste für den ZenOS-Seitenbrowser</td></tr>
</table>

## Danksagung

Die Idee, den Zugang über den OAuth Playground zu holen, stammt aus [gdrive.koplugin](https://github.com/moohaad/gdrive.koplugin) von moohaad (MIT). Code wurde nicht übernommen.

## Getestet auf

Kobo Libra Colour mit KOReader 2026.07.1 und ZenOS. Die automatischen Tests laufen gegen ein nachgebautes Drive (`tests/fake_drive.py`), dazu wurde alles mit einem echten Drive-Konto von Hand geprüft.

## Wer das gemacht hat

Der Code wurde vollständig von **Claude** geschrieben, einer KI von Anthropic (in Claude Code). Der Besitzer dieses Projekts hatte die Idee, hat das Plugin auf dem Kobo getestet und Rückmeldungen gegeben, aber keinen Code geschrieben.

Es gibt keine Gewährleistung und keinen festen Support. Fehlermeldungen gern als [Issue](../../issues), bitte mit der `crash.log` aus dem KOReader-Ordner. **Vorsicht:** Das Plugin löscht Dateien vom Gerät (erst nach bestandener Prüfsumme). Probiere es zuerst mit Büchern, die du ersetzen kannst.

## Lizenz

[MIT](LICENSE)
