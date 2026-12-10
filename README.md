<div align="center">

<img src="docs/icon.svg" width="112" alt="">

# Drive Library for KOReader

**Your Google Drive as a cloud library on your e-reader.**<br>
Move books and comics off the device, get them back with one tap.

![KOReader plugin](https://img.shields.io/badge/KOReader-plugin-2f6f4f) ![Version](https://img.shields.io/github/v/release/Akrota/koreader-drive-library?label=version&color=1f6feb) ![Downloads](https://img.shields.io/github/downloads/Akrota/koreader-drive-library/total?label=downloads&color=2ea043) ![License](https://img.shields.io/badge/license-MIT-8b949e)

<a href="https://github.com/Akrota/koreader-drive-library/releases/latest/download/drivelibrary.koplugin.zip"><img src="docs/download.svg" height="46" alt="Download the ZIP"></a>

[**Install**](#install) · [**Setup guide**](#setup-one-time) · [**Try the beta (0.6.0)**](https://github.com/Akrota/koreader-drive-library/releases/tag/v0.6.0-beta.2) · [**Report a problem**](../../issues) · [**Deutsch**](README.de.md)

</div>

---

## What it does

- **Frees up space.** The book goes to Drive, is checked, and only then removed from the device.
- **One tap to get it back.** Browse your Drive folder right on the e-reader.
- **Keeps your place.** Reading progress, notes and your own titles come back with the book.
- **Loads the next volume for you.** Optional, in the background.
- **English and German:** the plugin follows KOReader's language.

<div align="center">

<table>
<tr><td align="center" valign="top" width="33%"><img src="docs/screenshots/cloud-select.png" width="260" alt="Selection mode: download selected"><br><sub>Selection mode: download selected</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/offload-confirm.png" width="260" alt="Confirmation before moving a book to the cloud"><br><sub>Confirmation before moving a book to the cloud</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/menu.png" width="260" alt="Drive Library menu"><br><sub>Drive Library menu</sub></td></tr>
</table>

</div>

<details>
<summary><b>All features in detail</b></summary>

- **Move to cloud:** long-press a book or folder. The plugin uploads the file if it is not there yet, compares the checksum and only then deletes it from the device.
- **Cloud library:** Tools → Drive Library. Shows the Drive folder and, for each book, whether it is only in the cloud (☁) or also on the device (✓). Tap to download or open it.
- **Several at once:** mark books in selection mode, then Tools → Drive Library → "Move selected to cloud" (or the gesture for it).
- **Optional:** after closing a finished book, ask whether to move it to the cloud.
- **Rename and move:** in the cloud library long-press a book or folder → "Rename" or "Move …". The device follows. Rename or move something in your library in KOReader's file manager, and Drive does the same (later, if there is no Wi-Fi).
- **Back up new books (optional):** books that are not in Drive yet are uploaded in the background while charging or on Wi-Fi, without deleting them from the device.
- **Back up settings (optional):** daily or weekly while charging, KOReader's settings, reading statistics, history, gestures and collections go to the folder `.KOReader-Backup` in Drive. The last 5 backups stay. Wi-Fi passwords and the Drive sign-in stay on the device. Sign-ins, passwords and API keys that other plugins store in KOReader's settings are removed before uploading where the plugin recognises them. To restore, pick a backup under "Restore a backup from Drive …": KOReader restarts and puts it in place. Your current settings are set aside first, so you can go back.

*Rename and move, backing up new books and backing up/restoring settings are new in 0.6.0, currently a pre-release (test version). The stable version is 0.5.4.*

Your **local library** is your KOReader home folder, the folder where your books are. You can choose another one under Settings → "Local library".

The Drive folder is called `KOReader Library` by default. Its subfolders mirror the local library. If you upload from a PC yourself, use the same folder names, then the plugin recognises the files and does not upload them twice.

</details>

<details>
<summary><b>More screenshots</b></summary>

<table>
<tr><td align="center" valign="top" width="33%"><img src="docs/screenshots/not-signed-in.png" width="260" alt="Message while not signed in yet"><br><sub>Message while not signed in yet</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/how-it-works.png" width="260" alt="Help text for download, offload and background jobs"><br><sub>Help text for download, offload and background jobs</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/cloud-library.png" width="260" alt="Cloud library: the Drive folder"><br><sub>Cloud library: the Drive folder</sub></td></tr>
<tr><td align="center" valign="top" width="33%"><img src="docs/screenshots/cloud-folder.png" width="260" alt="A series: on the device (check mark) or only in the cloud (cloud icon)"><br><sub>A series: on the device (check mark) or only in the cloud (cloud icon)</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/progress.png" width="260" alt="Status line while uploading"><br><sub>Status line while uploading</sub></td><td align="center" valign="top" width="33%"><img src="docs/screenshots/settings.png" width="260" alt="Settings"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="33%"><img src="docs/screenshots/preload-menu.png" width="260" alt="Preload the next volume: off, 1, 2"><br><sub>Preload the next volume: off, 1, 2</sub></td></tr>
</table>

</details>

## Good to know

- **The `.sdr` folder (reading progress, custom titles, notes) goes to Drive with the book** and stays as a backup copy in `.adds/koreader/drivelibrary/sdr/`. Nothing stays behind in the library, empty folders disappear. When downloading, the `.sdr` comes back; an existing `.sdr` is never overwritten.
- **Moved-out books are missing from the library and series views** until you download them again.
- **Nothing is ever overwritten.** If Drive holds a different file with the same name, the local file stays and you get a message.
- **The plugin needs full access to your Drive**, otherwise it cannot see files you upload in the browser. It only works inside the chosen folder, but that is guaranteed by the plugin's code, not by Google. If the device is lost: revoke access at myaccount.google.com/permissions.

## Install

1. [**Download the ZIP**](https://github.com/Akrota/koreader-drive-library/releases/latest/download/drivelibrary.koplugin.zip) and unpack it. Older versions are under [Releases](../../releases).
2. Copy the folder **`drivelibrary.koplugin`** into KOReader's `plugins` folder (on a Kobo, for example, that is `.adds/koreader/plugins/`).
3. Restart KOReader and do the one-time setup below.

## Setup (one time)

You only do this once, on a computer, in about 10 to 15 minutes. At the end you copy **two small files** to your e-reader. Open the three parts one after the other:

| Part | You get |
| --- | --- |
| 1. Create your own Google project | `client_id.json` |
| 2. Allow access to your Drive | `refresh_token.txt` |
| 3. Copy both files to the e-reader | done |

Everything is free. The project is your own, so nobody else gets access to your Drive.

> The links take you straight to the right page, you don't have to search through menus. Check every time that **KOReader Drive** is the selected project at the top of the page.

<details>
<summary><b>Part 1: Create your Google project</b> (you get <code>client_id.json</code>)</summary>

Sign in with the Google account whose Drive you want to use.

**1. New project**
- Open [console.cloud.google.com/projectcreate](https://console.cloud.google.com/projectcreate)
- **Project name:** `KOReader Drive` → **Create**
- **Important:** Google stays on your previous project. Click **Select Project** in the notification (bell icon, top right), or pick `KOReader Drive` in the project list at the top. From now on it must be selected there.

**2. Switch on Google Drive**
- Open [the Google Drive API page](https://console.cloud.google.com/apis/library/drive.googleapis.com)
- **Enable**

**3. Describe your app**
- Open [Google Auth Platform](https://console.cloud.google.com/auth/overview) → **Get started**
- **App Information:** type `KOReader Drive` as **App name**, pick your email from the list under **User support email** → **Next**
- **Audience:** **External** → **Next**
- **Contact Information:** type your email address and press Enter → **Next**
- **Finish:** agree to the user data policy → **Continue** → **Create**

**4. Publish the app**
- First open [Branding](https://console.cloud.google.com/auth/branding) and scroll to **App domain**:
  - **Application home page** and **Application privacy policy link:** the address of a public page of your own, for example your GitHub profile `https://github.com/yourname`. The same address in both fields is fine. Google does not check its content.
  - **Authorized domains** → **Add domain:** only the domain of that address, without `https://` and without the rest, for example `github.com`
  - **Save**
- Then open [Audience](https://console.cloud.google.com/auth/audience) → **Publish app** → **Confirm** (the dialog "Push to production?")
- The publishing status now says **In production**

> Don't skip this. In "Testing" status your sign-in stops working after 7 days. Google doesn't have to review the app for your own use, you only see a warning when signing in (step 7).

**5. Create the first file**
- Open [Clients](https://console.cloud.google.com/auth/clients) → **Create client**
- **Application type:** **Web application**
- Under **Authorized redirect URIs** → **Add URI**, paste exactly:
  ```
  https://developers.google.com/oauthplayground
  ```
- **Create**
- In the window "OAuth client created": **Download JSON**, then **OK**. Google shows the secret key only this one time.
- The downloaded file is called `client_secret_….json`. Rename it to `client_id.json`.

</details>

<details>
<summary><b>Part 2: Allow access to your Drive</b> (you get <code>refresh_token.txt</code>)</summary>

This uses a Google tool called "OAuth 2.0 Playground". The change from step 5 can take 5 minutes (sometimes a few hours) to work.

**6. Enter your own client**
- Open [developers.google.com/oauthplayground](https://developers.google.com/oauthplayground)
- **Gear icon** (top right) → tick **Use your own OAuth credentials**
- Fill in **OAuth Client ID** and **OAuth Client secret**. Both are in your `client_id.json` (open it with a text editor, everything is in one long line): the text in quotes after `"client_id":` (ends with `.apps.googleusercontent.com`) and after `"client_secret":` (starts with `GOCSPX-`).
  For example, if the file says
  ```
  "client_id":"123-abc.apps.googleusercontent.com"
  ```
  you paste only `123-abc.apps.googleusercontent.com`, without the quotes. The same for the secret. Then **Close**.

**7. Allow access**
- Below the long list of APIs on the left, into the field **Input your own scopes**, paste:
  ```
  https://www.googleapis.com/auth/drive
  ```
- **Authorize APIs**, choose your account. Google may ask you to confirm it is you, for example on your phone.
- Google warns **"Google hasn't verified this app"**. That is expected, it is your own app: **Advanced** → **Go to KOReader Drive (unsafe)**
- On the next page the app asks for access to your Google Drive files → **Continue**

**8. Create the second file**
- **Exchange authorization code for tokens**
- The Playground then jumps to "Step 3". Click **Step 2** again to see the **Refresh token** field (it starts with `1//`). It is also on the right as `"refresh_token"`.
- Click into the **Refresh token** field, select everything (Ctrl+A, on a Mac Cmd+A) and copy it. Only this one, not the access token below it.
- Open a text editor (Windows: Notepad; Mac: TextEdit, then Format → Make Plain Text), paste it and save the file as `refresh_token.txt`: only the token, on one line, nothing else.

</details>

<details>
<summary><b>Part 3: Copy to the e-reader and test</b></summary>

**9. Put both files into a new folder `drivelibrary`** inside KOReader's folder. Connect the e-reader to the computer with a USB cable. On a Kobo, KOReader's folder is `.adds/koreader/`. The folder `.adds` is hidden: on Windows switch on View → Show → Hidden items, on a Mac press Cmd + Shift + . in Finder.

```
koreader/
├── drivelibrary/                ← create this folder
│   ├── client_id.json
│   └── refresh_token.txt
└── plugins/
    └── drivelibrary.koplugin/   ← the plugin (see Installation)
```

The two files do **not** go into the plugin folder.

**10. Test it**
- Restart KOReader and connect to Wi-Fi
- Tools → **Drive Library** → **Settings** → **Check sign-in**
- The folder `KOReader Library` is now created in your Drive, if it is missing. Done!

</details>

<details>
<summary><b>Something does not work?</b></summary>

| Problem | Solution |
| --- | --- |
| **Publish app** is greyed out | The fields on the Branding page are missing or not saved (step 4). |
| "Not signed in yet" | Check the folder name, both file names and the location (not inside the plugin folder). On Windows, make sure the file is not called `refresh_token.txt.txt`. |
| `redirect_uri_mismatch` in the Playground | The address in step 5 is missing, has a typo, or is not active yet. Wait a little. |
| You closed the window without downloading the JSON file | Create a new client (step 5). |
| Stops working after 7 days | The app was not published (step 4). Publish it, then repeat steps 6 to 8. |
| Stops working after months without use | Unused access expires after 6 months. Repeat steps 6 to 8 and replace `refresh_token.txt`. |

</details>

<details>
<summary><b>Step-by-step guide with pictures</b> (the same steps, with screenshots)</summary>

The screenshots show the English Google pages. Personal data is hidden. Google changes these pages now and then, so they may look a little different for you.

In the pictures the project and app are called `KOReader Drive Test`. Use `KOReader Drive` for yours. Sign in with the Google account whose Drive you want to use, and check every time that **KOReader Drive** is the selected project at the top of the page.

**1. Step 1:** Open [New project](https://console.cloud.google.com/projectcreate): type `KOReader Drive` as **Project name**, then **Create**.

<img src="docs/setup/01-new-project.png" width="480" alt="Step 1">

**2. Step 1:** Google stays on your old project: click **Select Project** in the notification (bell icon, top right), or pick `KOReader Drive` in the project list at the top.

<img src="docs/setup/02-select-project.png" width="480" alt="Step 1">

**3. Step 2:** Open the [Google Drive API page](https://console.cloud.google.com/apis/library/drive.googleapis.com): **Enable**.

<img src="docs/setup/03-enable-drive.png" width="480" alt="Step 2">

**4. Step 3:** Open [Google Auth Platform](https://console.cloud.google.com/auth/overview): **Get started**.

<img src="docs/setup/04-get-started.png" width="480" alt="Step 3">

**5. Step 3:** Type `KOReader Drive` as **App name**, pick your email from the list under **User support email**, then **Next**.

<img src="docs/setup/05-app-information.png" width="480" alt="Step 3">

**6. Step 3:** Audience **External**, then **Next**.

<img src="docs/setup/06-audience.png" width="480" alt="Step 3">

**7. Step 3:** Type your email address and press Enter, then **Next**.

<img src="docs/setup/07-contact-information.png" width="480" alt="Step 3">

**8. Step 3:** Agree to the policy, **Continue**, then **Create**.

<img src="docs/setup/08-finish.png" width="480" alt="Step 3">

**9. Step 4:** Open [Branding](https://console.cloud.google.com/auth/branding): the address of a page of your own (e.g. your GitHub profile) in both link fields, under **Authorized domains** only its domain (e.g. `github.com`), then **Save**.

<img src="docs/setup/10-branding.png" width="480" alt="Step 4">

**10. Step 4:** Then open [Audience](https://console.cloud.google.com/auth/audience): **Publish app**, then **Confirm**.

<img src="docs/setup/11-push-to-production.png" width="480" alt="Step 4">

**11. Step 4:** The status now says **In production**. Don't skip this: in "Testing" status your sign-in would stop working after 7 days.

<img src="docs/setup/12-in-production.png" width="480" alt="Step 4">

**12. Step 5:** Open [Clients](https://console.cloud.google.com/auth/clients): **Create client**.

<img src="docs/setup/13-clients.png" width="480" alt="Step 5">

**13. Step 5:** Application type **Web application**.

<img src="docs/setup/14-application-type.png" width="480" alt="Step 5">

**14. Step 5:** Under **Authorized redirect URIs**: **Add URI**, paste `https://developers.google.com/oauthplayground`, then **Create**.

<img src="docs/setup/15-redirect-uri.png" width="480" alt="Step 5">

**15. Step 5:** **Download JSON**, then **OK**. Google shows the secret only this once. The downloaded file is called `client_secret_….json`: rename it to `client_id.json`.

<img src="docs/setup/16-client-created.png" width="480" alt="Step 5">

**16. Step 6:** The downloaded file, opened in a text editor (rename it to `client_id.json`). You need the two marked values: the text in quotes after `"client_id":` and after `"client_secret":`, each without the quotes. Example: from `"client_id":"123-abc.apps.googleusercontent.com"` you copy only `123-abc.apps.googleusercontent.com`.

<img src="docs/setup/17-json-file.png" width="480" alt="Step 6">

**17. Step 6:** Open the [OAuth 2.0 Playground](https://developers.google.com/oauthplayground): the **gear icon**. The client from step 5 can take 5 minutes (sometimes a few hours) to work; if you get `redirect_uri_mismatch` later, wait a little and try again.

<img src="docs/setup/18-playground.png" width="480" alt="Step 6">

**18. Step 6:** Tick **Use your own OAuth credentials**. Paste the client ID into **OAuth Client ID** and the secret into **OAuth Client secret**, then **Close**.

<img src="docs/setup/19-own-credentials.png" width="480" alt="Step 6">

**19. Step 7:** Into the field below the list (**Input your own scopes**) paste `https://www.googleapis.com/auth/drive`, then **Authorize APIs**.

<img src="docs/setup/20-scope.png" width="480" alt="Step 7">

**20. Step 7:** Choose the account whose Drive you want to use. Google may ask you to confirm it is you, for example on your phone.

<img src="docs/setup/21-choose-account.png" width="480" alt="Step 7">

**21. Step 7:** "Google hasn't verified this app" (here in German): **Advanced**.

<img src="docs/setup/22-unverified-warning.png" width="480" alt="Step 7">

**22. Step 7:** **Go to … (unsafe)**. It is your own app.

<img src="docs/setup/23-unverified-advanced.png" width="480" alt="Step 7">

**23. Step 7:** Access to your Drive files: **Continue** (here in German).

<img src="docs/setup/24-consent.png" width="480" alt="Step 7">

**24. Step 8:** **Exchange authorization code for tokens**.

<img src="docs/setup/25-exchange-code.png" width="480" alt="Step 8">

**25. Step 8:** The Playground jumps to Step 3, so click **Step 2** again. Click into the **Refresh token** field (marked; it starts with `1//`), select all and copy it. Only this one, not the access token below it.

Then open a text editor (Windows: Notepad; Mac: TextEdit, then Format → Make Plain Text), paste it, and save the file as `refresh_token.txt`: just the token, nothing else, on one line. On Windows check that it is not saved as `refresh_token.txt.txt`.

<img src="docs/setup/26-refresh-token.png" width="480" alt="Step 8">

**Last steps (no pictures):**

**26. Step 9:** Put both files into a new folder `drivelibrary` inside KOReader's folder. Connect the e-reader to the computer with a USB cable. On a Kobo, KOReader's folder is `.adds/koreader/`. The folder `.adds` is hidden: on Windows switch on View → Show → Hidden items, on a Mac press Cmd + Shift + . in Finder.

```
koreader/
├── drivelibrary/                ← create this folder
│   ├── client_id.json
│   └── refresh_token.txt
└── plugins/
    └── drivelibrary.koplugin/   ← the plugin (see Installation)
```

The two files do **not** go into the plugin folder.

**27. Step 10:** Test it
- Restart KOReader and connect to Wi-Fi
- Tools → **Drive Library** → **Settings** → **Check sign-in**
- The folder `KOReader Library` is now created in your Drive, if it is missing. Done!

</details>

<details>
<summary><b>Security</b></summary>

The connection to Google uses a verified certificate. `client_id.json` and `refresh_token.txt` are like passwords: do not share or publish them.

</details>

## More KOReader plugins

<table>
<tr><td><a href="https://github.com/Akrota/koreader-comic-display"><img src="https://raw.githubusercontent.com/Akrota/koreader-comic-display/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-comic-display"><b>Comic Display</b></a><br>Refresh against ghosting, dark borders and a clock for comics</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-comic-levels"><img src="https://raw.githubusercontent.com/Akrota/koreader-comic-levels/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-comic-levels"><b>Levels / Tonwerte</b></a><br>Tone curve for comics</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-comic-panel-zoom"><img src="https://raw.githubusercontent.com/Akrota/koreader-comic-panel-zoom/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-comic-panel-zoom"><b>Comic Panel Zoom</b></a><br>Panel-by-panel view (fork of JorgeTheFox's plugin)</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-comic-dual-page"><img src="https://raw.githubusercontent.com/Akrota/koreader-comic-dual-page/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-comic-dual-page"><b>Comic Dual Page</b></a><br>Double pages with detection (fork of KORComic)</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-cbz-converter"><img src="https://raw.githubusercontent.com/Akrota/koreader-cbz-converter/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-cbz-converter"><b>CBZ Converter</b></a><br>Convert comics, PDF and EPUB to CBZ on the device</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-folder-to-series"><img src="https://raw.githubusercontent.com/Akrota/koreader-folder-to-series/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-folder-to-series"><b>Folder to series</b></a><br>Comic folders to series with volume numbers</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-story-recall"><img src="https://raw.githubusercontent.com/Akrota/koreader-story-recall/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-story-recall"><b>Story Recall</b></a><br>Spoiler-free AI recap for books</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-guitar-tab-reader"><img src="https://raw.githubusercontent.com/Akrota/koreader-guitar-tab-reader/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-guitar-tab-reader"><b>Guitar Tab Reader</b></a><br>Guitar tabs and chords for e-ink</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-wifi-while-charging"><img src="https://raw.githubusercontent.com/Akrota/koreader-wifi-while-charging/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-wifi-while-charging"><b>Wi-Fi while charging</b></a><br>Keep Wi-Fi on while charging</td></tr>
<tr><td><a href="https://github.com/Akrota/koreader-zen-page-browser-gesture"><img src="https://raw.githubusercontent.com/Akrota/koreader-zen-page-browser-gesture/main/docs/icon.svg" width="40" alt=""></a></td><td><a href="https://github.com/Akrota/koreader-zen-page-browser-gesture"><b>Zen page browser gesture</b></a><br>Gesture for the ZenOS page browser</td></tr>
</table>

## Tested on

Kobo Libra Colour with KOReader 2026.07.1 and ZenOS. The automated tests run against a replica of Drive (`tests/fake_drive.py`); everything was also checked by hand with a real Drive account.

## Who made this

The code was written entirely by **Claude**, an AI by Anthropic (in Claude Code). The owner of this project had the idea, tested the plugin on the Kobo and gave feedback, but did not write any code.

There is no warranty and no fixed support. Bug reports are welcome as an [issue](../../issues), please attach the `crash.log` from the KOReader folder. **Careful:** the plugin deletes files from the device (only after the checksum matched). Try it with books you can replace first.

## Credits

The idea of getting access through the OAuth Playground comes from [gdrive.koplugin](https://github.com/moohaad/gdrive.koplugin) by moohaad (MIT). No code was taken.

## License

[MIT](LICENSE)

---

<details>
<summary><b>Deutsche Beschreibung</b></summary>

Google Drive als Cloud-Bibliothek: Bücher und Comics vom Gerät auslagern und bei Bedarf wieder herunterladen. Lesestand und eigene Angaben bleiben erhalten.

### Was es macht

- **In Cloud auslagern:** Lang auf ein Buch oder einen Ordner drücken. Das Plugin lädt die Datei hoch, falls sie noch fehlt, vergleicht die Prüfsumme und löscht sie erst danach vom Gerät.
- **Cloud-Bibliothek:** Werkzeuge → Drive-Bibliothek. Zeigt den Drive-Ordner und bei jedem Buch, ob es nur in der Cloud (☁) oder auch auf dem Gerät (✓) liegt. Antippen lädt es herunter oder öffnet es.
- **Mehrere auf einmal:** Im Auswahl-Modus Bücher markieren, dann Werkzeuge → Drive-Bibliothek → „Ausgewählte auslagern“ oder die Geste dafür.
- **Optional:** Nach dem Schließen eines fertig gelesenen Buchs fragen, ob es ausgelagert werden soll.
- **Umbenennen und verschieben:** In der Cloud-Bibliothek lang auf ein Buch oder einen Ordner drücken → „Umbenennen“ oder „Verschieben …“. Das Gerät folgt. Benennst du im Dateimanager von KOReader etwas in deiner Bibliothek um oder verschiebst es, macht Drive es nach (ohne WLAN später).
- **Neue Bücher sichern (optional):** Bücher, die noch nicht in Drive liegen, werden beim Laden oder bei WLAN im Hintergrund hochgeladen, ohne sie vom Gerät zu löschen.
- **Einstellungen sichern (optional):** Täglich oder wöchentlich am Ladekabel kommen KOReaders Einstellungen, Lesestatistik, Verlauf, Gesten und Sammlungen in den Ordner `.KOReader-Backup` in Drive. Die letzten 5 Stände bleiben. WLAN-Passwörter und die Drive-Anmeldung bleiben auf dem Gerät. Anmeldungen, Passwörter und API-Schlüssel, die andere Plugins in KOReaders Einstellungen ablegen, werden vor dem Hochladen entfernt, soweit das Plugin sie erkennt. Zurückspielen: unter „Gesicherten Stand aus Drive laden …“ einen Stand wählen, KOReader startet neu und setzt ihn ein. Der jetzige Stand wird vorher beiseitegelegt.

*Umbenennen und Verschieben, neue Bücher sichern sowie Einstellungen sichern und zurückspielen sind neu in 0.6.0, zurzeit eine Vorabversion zum Testen. Die stabile Version ist 0.5.4.*

Deine **lokale Bibliothek** ist dein KOReader-Home-Ordner, also der Ordner, in dem deine Bücher liegen. Unter Einstellungen → „Lokale Bibliothek“ kannst du einen anderen wählen.

Der Ordner in Drive heißt standardmäßig `KOReader Library`. Seine Unterordner entsprechen denen der lokalen Bibliothek. Lädst du am PC selbst hoch, nimm dieselben Ordnernamen, dann erkennt das Plugin die Dateien und lädt sie nicht doppelt hoch.

### Wichtig zu wissen

- **Der `.sdr`-Ordner (Lesestand, eigene Titel, Notizen) geht beim Auslagern mit nach Drive** und bleibt zusätzlich als Sicherheitskopie in `.adds/koreader/drivelibrary/sdr/`. In der Bibliothek bleibt nichts zurück, leere Ordner verschwinden. Beim Herunterladen kommt die `.sdr` zurück; eine vorhandene `.sdr` wird nie überschrieben.
- **Ausgelagerte Bücher fehlen in Bibliothek und Reihen**, bis du sie wieder herunterlädst.
- **Es wird nie etwas überschrieben.** Liegt in Drive eine andere Datei mit demselben Namen, bleibt die lokale Datei liegen und du bekommst eine Meldung.
- **Das Plugin braucht vollen Zugriff auf dein Drive**, sonst sieht es keine Dateien, die du im Browser hochlädst. Es arbeitet nur im gewählten Ordner, das stellt aber nur der Code des Plugins sicher, nicht Google. Geht das Gerät verloren: Zugriff unter myaccount.google.com/permissions entziehen.

Die ausführliche deutsche Anleitung steht in der [README.de.md](README.de.md).

</details>
