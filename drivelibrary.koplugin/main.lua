-- Drive-Bibliothek: Google Drive als Cloud-Bibliothek. Buecher auslagern (erst pruefen, dann loeschen)
-- und bei Bedarf wieder herunterladen. Die .sdr (Lesestand, eigene Angaben) geht mit nach Drive und bleibt
-- als Sicherheitskopie im Plugin-Ordner; in der Bibliothek bleibt nichts zurueck, leere Ordner verschwinden.
local Api = require("gdl_api")
local DataStorage = require("datastorage")
local Sdr = require("gdl_sdr")
local Secrets = require("gdl_secrets")
local Browser = require("gdl_browser")
local ConfirmBox = require("ui/widget/confirmbox")
local Dispatcher = require("dispatcher")
local InfoMessage = require("ui/widget/infomessage")
local InputDialog = require("ui/widget/inputdialog")
local Job = require("gdl_job")
local PathChooser = require("ui/widget/pathchooser")
local T = require("gdl_i18n")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local lfs = require("libs/libkoreader-lfs")
local logger = require("logger")

local DriveLibrary = WidgetContainer:extend{
    name = "drivelibrary",
    is_doc_only = false,
}

local BOOK_EXT = { cbz = true, cbr = true, cb7 = true, cbt = true, epub = true, kepub = true, pdf = true, mobi = true, azw = true, azw3 = true, djvu = true, fb2 = true }
local SETTINGS_KEY = "drivelibrary"
local DEFAULT_FOLDER = "KOReader Library"

local function settings()
    return G_reader_settings:readSetting(SETTINGS_KEY, {})
end

local function ext_of(path)
    return (path:match("%.([^./]+)$") or ""):lower()
end

function DriveLibrary:isBook(name)
    if name:sub(1, 2) == "._" then return false end
    return BOOK_EXT[ext_of(name)] == true
end

function DriveLibrary:rootDir()
    -- Eigene Wahl, sonst KOReaders Home-Ordner, sonst (wie KOReader) der Standardordner des Geraets.
    local dir = settings().root_dir or G_reader_settings:readSetting("home_dir") or require("device").home_dir or "."
    return (dir:gsub("/+$", ""))
end

function DriveLibrary:folderName()
    return settings().folder_name or DEFAULT_FOLDER
end

--- Pfad relativ zur Bibliothek. @return { "comics", "Akira" }, "Band.cbz" oder nil
function DriveLibrary:relParts(path)
    local root = self:rootDir() .. "/"
    if path:sub(1, #root) ~= root then return nil end
    local parts = {}
    for p in path:sub(#root + 1):gmatch("[^/]+") do parts[#parts + 1] = p end
    local name = table.remove(parts)
    return parts, name
end

function DriveLibrary:errorText(key)
    if key == "no_credentials" then return T("no_credentials", Api.credentialsDir()) end
    return Job.errorText(key)
end

--- Im Werkzeuge-Menue weit oben einreihen: direkt nach Story Recall, Guitar Tab Reader und Comic Display
--- (die stellen sich selbst an den Anfang), sonst ganz oben.
function DriveLibrary.placeInToolsMenu()
    local TOP = { story_recall = true, guitar_tab_reader = true, comicdisplay = true }
    for _, mod in ipairs({ "ui/elements/reader_menu_order", "ui/elements/filemanager_menu_order" }) do
        local ok, order = pcall(require, mod)
        local tools = ok and type(order) == "table" and order.tools
        if type(tools) == "table" then
            for i = #tools, 1, -1 do if tools[i] == "drivelibrary" then table.remove(tools, i) end end
            local pos = 1
            for i, key in ipairs(tools) do if TOP[key] then pos = i + 1 end end
            table.insert(tools, pos, "drivelibrary")
        end
    end
end

function DriveLibrary:init()
    DriveLibrary.instance = self
    DriveLibrary.installMoveHook()
    DriveLibrary.installExitHook()
    DriveLibrary.placeInToolsMenu()
    self.ui.menu:registerToMainMenu(self)
    self:onDispatcherRegisterActions()
    if self.ui.addFileDialogButtons then
        self.ui:addFileDialogButtons("drivelibrary", function(file, is_file)
            local fits = is_file and self:isBook(file) and self:relParts(file) ~= nil
            local folder = not is_file and self:relParts((file:gsub("/+$", "")) .. "/x") ~= nil
            if not (fits or folder) then return end
            return { {
                text = is_file and T("button_offload") or T("button_offload_dir"),
                callback = function()
                    local FileManager = require("apps/filemanager/filemanager")
                    local fm = FileManager.instance
                    if fm and fm.file_dialog then UIManager:close(fm.file_dialog) end
                    if is_file then
                        self:confirmOffload({ file })
                    else
                        self:confirmOffload(self:booksIn(file))
                    end
                end,
            } }
        end)
    end
    -- Uebrig gebliebener Stand zum Zurueckspielen (z. B. nach einem Absturz): weg damit
    if not DriveLibrary.pending_restore and not Job.isRunning() and Sdr.isDir(DriveLibrary.restoreStage()) then
        Sdr.remove(DriveLibrary.restoreStage())
    end
    -- Ebenso eine liegen gebliebene Kopie der Einstellungen (Sicherung wurde unterbrochen)
    if not Job.isRunning() and Sdr.isDir(DriveLibrary.backupStage()) then Sdr.remove(DriveLibrary.backupStage()) end
    -- Kurz nach dem Start einmal pruefen, ob gesichert werden soll (nur im Dateimanager, nur einmal)
    if self.ui.file_chooser and not DriveLibrary.startup_checked then
        DriveLibrary.startup_checked = true
        UIManager:scheduleIn(DriveLibrary.STARTUP_DELAY, function() DriveLibrary.autoRun() end)
    end
end

function DriveLibrary:onDispatcherRegisterActions()
    Dispatcher:registerAction("drivelibrary_open", { category = "none", event = "DriveLibraryOpen", title = T("menu_title") .. ": " .. T("open_cloud"), general = true })
    Dispatcher:registerAction("drivelibrary_offload_selected", { category = "none", event = "DriveLibraryOffloadSelected", title = T("menu_title") .. ": " .. T("offload_selected"), filemanager = true })
end

function DriveLibrary:onDriveLibraryOpen()
    self:openCloud()
    return true
end

function DriveLibrary:onDriveLibraryOffloadSelected()
    self:offloadSelected()
    return true
end

-- Ausgewaehlte Dateien aus KOReaders/ZenOS' Auswahl-Modus
function DriveLibrary:selectedBooks()
    local ok, FileManager = pcall(require, "apps/filemanager/filemanager")
    local fm = ok and FileManager.instance
    local list = {}
    if fm and fm.selected_files then
        for file in pairs(fm.selected_files) do
            if self:isBook(file) then list[#list + 1] = file end
        end
    end
    table.sort(list)
    return list
end

function DriveLibrary:offloadSelected()
    local list = self:selectedBooks()
    if #list == 0 then
        UIManager:show(InfoMessage:new{ text = T("no_books") })
        return
    end
    self:confirmOffload(list)
end

--- Alle Buecher in einem Ordner, auch in Unterordnern
function DriveLibrary:booksIn(dir)
    local list = {}
    local function scan(d)
        for name in lfs.dir(d) do
            if name ~= "." and name ~= ".." and name:sub(1, 1) ~= "." then
                local p = d .. "/" .. name
                local mode = lfs.attributes(p, "mode")
                if mode == "directory" then
                    if not name:match("%.sdr$") then scan(p) end
                elseif mode == "file" and self:isBook(name) then
                    list[#list + 1] = p
                end
            end
        end
    end
    scan((dir:gsub("/+$", "")))
    table.sort(list)
    return list
end

function DriveLibrary:openFile()
    local ok, ReaderUI = pcall(require, "apps/reader/readerui")
    local ui = ok and ReaderUI.instance
    return ui and ui.document and ui.document.file or nil
end

function DriveLibrary:checkCredentials()
    local c, err = Api.credentials()
    if c then return true end
    UIManager:show(InfoMessage:new{ text = self:errorText(err) })
    return false
end

--- Auftrag zum Auslagern, mit Lesedaten (.sdr) und Ort der Sicherheitskopie
function DriveLibrary:offloadTask(file, parts, name, root_name)
    return {
        kind = "offload", file = file, rel = parts, name = name, root_name = root_name or self:folderName(),
        sdr = Sdr.localDir(file),
        sdr_archive = Sdr.archivePath(DataStorage:getDataDir(), parts, name),
        root = self:rootDir(),
    }
end

function DriveLibrary:confirmOffload(files)
    if #files == 0 then
        UIManager:show(InfoMessage:new{ text = T("no_books") })
        return
    end
    if not self:checkCredentials() then return end
    local tasks = {}
    local open_file = self:openFile()
    for _, file in ipairs(files) do
        local parts, name = self:relParts(file)
        if not parts then
            UIManager:show(InfoMessage:new{ text = T("local_only_root", file) })
            return
        end
        if file == open_file then
            UIManager:show(InfoMessage:new{ text = T("in_reader_open") })
            return
        end
        tasks[#tasks + 1] = self:offloadTask(file, parts, name)
    end
    local text = #tasks == 1 and T("offload_q_one", tasks[1].name) or T("offload_q_many", #tasks)
    self.offload_box = ConfirmBox:new{
        text = text,
        ok_text = T("offload"),
        ok_callback = function() self:startJobs(tasks) end,
    }
    self.offload_box.tasks = tasks
    UIManager:show(self.offload_box)
end

function DriveLibrary:startJobs(tasks)
    if not self:checkCredentials() then return end
    local NetworkMgr = require("ui/network/manager")
    NetworkMgr:runWhenOnline(function()
        if Job.add(tasks) then
            UIManager:show(InfoMessage:new{ text = T("started"), timeout = 3 })
        else
            UIManager:show(InfoMessage:new{ text = T("queued"), timeout = 2 })
        end
    end)
end

function DriveLibrary:openBook(path)
    if Browser.current and Browser.current.menu then
        UIManager:close(Browser.current.menu)
        Browser.current = nil
    end
    require("apps/reader/readerui"):showReader(path)
end

function DriveLibrary:openCloud()
    if not self:checkCredentials() then return end
    local NetworkMgr = require("ui/network/manager")
    NetworkMgr:runWhenOnline(function()
        local name = self:folderName()
        local root, err = Api.ensureFolder("root", name, true)
        if not root then
            UIManager:show(InfoMessage:new{ text = self:errorText(err) })
            return
        end
        Browser.show(self, root, name)
    end)
end

function DriveLibrary:checkLogin()
    if not self:checkCredentials() then return end
    local NetworkMgr = require("ui/network/manager")
    NetworkMgr:runWhenOnline(function()
        local name = self:folderName()
        local root, err = Api.ensureFolder("root", name, true)
        local files
        if root then files, err = Api.list(root) end
        if not files then
            UIManager:show(InfoMessage:new{ text = self:errorText(err) })
            return
        end
        UIManager:show(InfoMessage:new{ text = T("login_ok", name, #files) })
    end)
end

-- ── Nach dem Auftrag ─────────────────────────────────────────────────────────────────────────────
local function refresh_file_manager()
    local ok, FileManager = pcall(require, "apps/filemanager/filemanager")
    local fm = ok and FileManager.instance
    if fm and fm.file_chooser then
        if fm.file_chooser._zen_clear_item_table_cache then pcall(fm.file_chooser._zen_clear_item_table_cache, fm.file_chooser) end
        fm.file_chooser:refreshPath()
    end
end

--- Datei nach bestandener Pruefung entfernen. Die .sdr bleibt absichtlich liegen.
-- @return true, wenn die Datei weg ist
function DriveLibrary.removeBookFile(file)
    local ok_r, ReaderUI = pcall(require, "apps/reader/readerui")
    local ui = ok_r and ReaderUI.instance
    if ui and ui.document and ui.document.file == file then return false end
    if not os.remove(file) then return false end
    local ok_l, BookList = pcall(require, "ui/widget/booklist")
    if ok_l and BookList.resetBookInfoCache then pcall(BookList.resetBookInfoCache, file) end
    local ok_b, BIM = pcall(require, "bookinfomanager")
    if ok_b and BIM and BIM.deleteBookInfo then pcall(BIM.deleteBookInfo, BIM, file) end
    local ok_h, ReadHistory = pcall(require, "readhistory")
    if ok_h then pcall(ReadHistory.fileDeleted, ReadHistory, file) end
    logger.info("DriveLibrary: offloaded", file)
    return true
end

local function free_space_text()
    local ok, util = pcall(require, "util")
    local plugin_root = DriveLibrary.rootDir()
    if not ok or not util.diskUsage or not plugin_root then return nil end
    local ok2, usage = pcall(util.diskUsage, plugin_root)
    if ok2 and usage and usage.available and usage.available > 0 then
        return T("done_space", Browser.sizeText(usage.available))
    end
end

local function notify(text)
    local ok, Notification = pcall(require, "ui/widget/notification")
    if ok and Notification and Notification.notify then
        pcall(Notification.notify, Notification, text)
    else
        UIManager:show(InfoMessage:new{ text = text, timeout = 3 })
    end
end
DriveLibrary.notify = notify

local function show_summary(r)
    refresh_file_manager()
    if r.moved and Browser.current and Browser.current.menu and UIManager:isWidgetShown(Browser.current.menu) then
        pcall(Browser.current.load, Browser.current)
    else
        Browser.refreshCurrent()
    end
    -- Voller Sicherungs-Lauf: gleich weitermachen, solange noch Buecher fehlen
    if (r.backed_up or 0) >= DriveLibrary.BACKUP_BATCH and not r.cancelled then
        UIManager:scheduleIn(30, function() DriveLibrary.autoRun(true) end)
    end
    -- Zurueckspielen geladen: die Frage nach dem Neustart kommt von Job.on_settings_restored
    if r.restored and #r.fail == 0 and not r.cancelled then return end
    -- Hintergrund-Auftraege beim Lesen: nur ein kurzer Hinweis, kein Fenster
    if r.quiet then
        if #r.fail > 0 then
            notify(T("note_failed", #r.fail))
            for _, l in ipairs(r.fail) do logger.warn("DriveLibrary:", l) end
        elseif r.prefetched then
            local all = r.prefetched_all or { r.prefetched }
            if #all > 1 then
                notify(T("note_prefetched_n", #all, (all[1]:gsub("%.[^.]+$", ""))))
            else
                notify(T("note_prefetched", (all[1]:gsub("%.[^.]+$", ""))))
            end
        elseif r.offloaded > 0 then
            notify(T("note_offloaded", r.offloaded))
        elseif (r.backup_uploaded or 0) > 0 then
            notify(T("note_backed_up", r.backup_uploaded))
        elseif r.settings_backed then
            notify(T("note_settings_backed"))
        end
        return
    end
    -- Einzelner Download zum Oeffnen: direkt fragen
    if #r.fail == 0 and not r.cancelled and r.offloaded == 0 and r.last_download and r.last_download.open_after then
        local task = r.last_download
        UIManager:show(ConfirmBox:new{
            text = T("open_now", task.name),
            ok_text = T("open"),
            cancel_text = T("later"),
            ok_callback = function()
                if Browser.current and Browser.current.menu then
                    UIManager:close(Browser.current.menu)
                    Browser.current = nil
                end
                require("apps/reader/readerui"):showReader(task.dest)
            end,
        })
        return
    end
    local lines = { T("done_title") }
    if r.offloaded > 0 then lines[#lines + 1] = T("done_offload", r.offloaded) end
    if r.downloaded > 0 then lines[#lines + 1] = T("done_download", r.downloaded) end
    if (r.backed_up or 0) > 0 then lines[#lines + 1] = T("done_backup", r.backed_up, r.backup_uploaded or 0) end
    if r.settings_backed then lines[#lines + 1] = T("done_settings") end
    if (r.moved or 0) > 0 then lines[#lines + 1] = T("done_moved", r.moved) end
    if #r.fail > 0 then lines[#lines + 1] = T("done_failed", #r.fail) end
    if r.cancelled then lines[#lines + 1] = T("done_cancelled") end
    for _, l in ipairs(r.fail) do lines[#lines + 1] = "• " .. l end
    local free = free_space_text()
    if free then lines[#lines + 1] = free end
    UIManager:show(InfoMessage:new{ text = table.concat(lines, "\n") })
end

local function refresh_open_menu()
    for _, mod in ipairs({ "apps/reader/readerui", "apps/filemanager/filemanager" }) do
        local ok, UI = pcall(require, mod)
        local ui = ok and UI.instance
        local container = ui and ui.menu and ui.menu.menu_container
        local menu = container and container[1]
        if menu and type(menu.item_table) == "table" and menu.updateItems and UIManager:isWidgetShown(container) then
            for _, item in ipairs(menu.item_table) do
                if type(item) == "table" and item.gdl_status then
                    menu:updateItems()
                    return
                end
            end
        end
    end
end

Job.on_change = refresh_open_menu
Job.on_finish = show_summary
Job.on_offloaded = function(task, result)
    if not DriveLibrary.removeBookFile(task.file) then return false end
    -- Lesedaten: nur wenn sie in Drive geprueft sind, in die Sicherheitskopie verschieben
    if result and result.sdr and task.sdr and Sdr.isDir(task.sdr) then
        if Sdr.copyDir(task.sdr, task.sdr_archive, true) then
            Sdr.remove(task.sdr)
        else
            logger.warn("DriveLibrary: sdr archive copy failed, keeping", task.sdr)
        end
    elseif task.sdr and Sdr.isDir(task.sdr) and not Sdr.hasFiles(task.sdr) then
        Sdr.remove(task.sdr) -- leerer .sdr-Ordner
    end
    -- Markierung "ausgelagert", auch ohne Lesedaten (leerer Ordner in der Sicherheitskopie):
    -- so weiss das Vorladen ohne Netz, dass es diesen Band gibt
    if task.sdr_archive and not Sdr.isDir(task.sdr_archive) then require("util").makePath(task.sdr_archive) end
    if task.root then Sdr.removeEmptyParents(task.file:match("^(.*)/[^/]+$"), task.root) end
    return true
end

local function online()
    if DriveLibrary.force_online ~= nil then return DriveLibrary.force_online end -- nur fuer Tests
    local ok, NetworkMgr = pcall(require, "ui/network/manager")
    if not ok then return false end
    local ok2, connected = pcall(NetworkMgr.isConnected, NetworkMgr)
    return ok2 and connected and true or false
end
DriveLibrary.online = online

--- Flugmodus an? (Flugmodus-Plugin von KOReader/ZenOS, falls installiert)
local function airplane()
    local api = package.loaded["utils/flight_utilities"]
    local get = api and (api.getFlightStatus or api.getStatus)
    if type(get) == "function" then
        local ok, on = pcall(get, api)
        if ok and on == true then return true end
    end
    return G_reader_settings:isTrue("airplanemode")
end

--- WLAN still einschalten (ohne Fenster) und dann fn ausfuehren. Im Flugmodus nichts tun.
local function with_wifi(fn)
    if online() then return fn() end
    if DriveLibrary.force_online ~= nil or airplane() then return end
    local ok, NetworkMgr = pcall(require, "ui/network/manager")
    if not ok then return end
    pcall(NetworkMgr.enableWifi, NetworkMgr, function()
        if online() then fn() end
    end, false)
end
DriveLibrary.with_wifi = with_wifi

--- Hat der Nutzer das WLAN von Hand ausgeschaltet? (KOReader merkt sich das; automatisches Abschalten zaehlt nicht)
-- Dann schaltet das Sichern es nicht wieder ein.
local function wifi_off_by_user()
    return not G_reader_settings:isTrue("wifi_was_on")
end

--- Ist gerade KOReaders Frage "Speicher ueber USB freigeben?" offen?
local function usb_question_open()
    local ms = package.loaded["ui/elements/mass_storage"]
    local widget = type(ms) == "table" and ms.usbms_widget
    return widget and UIManager:isWidgetShown(widget) and true or false
end

local function book_exts()
    local list = {}
    for e in pairs(BOOK_EXT) do list[#list + 1] = e end
    return list
end

-- ── Sichern ohne Loeschen (1), Einstellungen sichern (2) ─────────────────────────────────────────
DriveLibrary.STARTUP_DELAY = 60     -- Sekunden nach dem Start, bevor geprueft wird
DriveLibrary.AUTO_GAP = 600         -- hoechstens alle 10 Minuten von selbst pruefen
DriveLibrary.BACKUP_BATCH = 20      -- Buecher pro Lauf; danach geht es im naechsten Lauf weiter
DriveLibrary.SETTINGS_KEEP = 5      -- so viele Einstellungs-Staende bleiben in Drive
DriveLibrary.BACKUP_FOLDER = ".KOReader-Backup"
DriveLibrary.USB_WAIT = 30          -- USB-Frage offen: so viele Sekunden spaeter noch einmal pruefen
-- Nur diese Dateien und Ordner (keine Passwoerter oder Schluessel: network.lua, story_recall_keys.lua,
-- Zugangsdaten der Drive-Bibliothek, Cloud- und Wallabag-Konten bleiben auf dem Geraet). Anmeldungen, die
-- andere Plugins in diesen Dateien ablegen, entfernt gdl_secrets.lua vor dem Hochladen.
DriveLibrary.SETTINGS_FILES = {
    "settings.reader.lua", "history.lua", "defaults.custom.lua",
    "settings/statistics.sqlite3", "settings/vocabulary_builder.sqlite3", "settings/story_recall_series.lua",
    "settings/gestures.lua", "settings/collection.lua", "settings/bookshortcuts.lua", "settings/lookup_history.lua",
    "settings/profiles.lua", "settings/customisablesleepscreen.lua", "settings/customisablesleepscreen_presets.lua",
    "settings/comicpanelzoom.json",
}
DriveLibrary.SETTINGS_DIRS = { "settings/ZenOS", "patches", "styletweaks" }

local function is_charging()
    if DriveLibrary.force_charging ~= nil then return DriveLibrary.force_charging end -- nur fuer Tests
    local ok, Device = pcall(require, "device")
    if not ok or not Device.getPowerDevice then return false end
    local ok2, charging = pcall(function() return Device:getPowerDevice():isCharging() end)
    return ok2 and charging == true
end

local backup_index_cache
local function backup_index()
    if not backup_index_cache then
        backup_index_cache = require("luasettings"):open(Api.credentialsDir() .. "/backup_index.lua")
    end
    return backup_index_cache
end
DriveLibrary.backupIndex = backup_index

local function file_sig(file)
    local a = lfs.attributes(file)
    return a and a.mode == "file" and (a.size .. ":" .. a.modification) or nil
end

--- Buecher der Bibliothek, die noch nicht (in diesem Stand) nach Drive gesichert sind
function DriveLibrary:backupCandidates(limit)
    local idx = backup_index()
    local open = self:openFile()
    local out = {}
    for _, file in ipairs(self:booksIn(self:rootDir())) do
        if file ~= open and not file:match("%.part$") then
            local sig = file_sig(file)
            if sig and idx:readSetting(file) ~= sig then
                out[#out + 1] = file
                if limit and #out >= limit then break end
            end
        end
    end
    return out
end

function DriveLibrary:backupTasks(limit)
    local tasks = {}
    for _, file in ipairs(self:backupCandidates(limit)) do
        local parts, name = self:relParts(file)
        if parts then
            local task = self:offloadTask(file, parts, name)
            task.kind, task.quiet = "backup", true
            tasks[#tasks + 1] = task
        end
    end
    return tasks
end

Job.on_backed_up = function(task)
    local sig = file_sig(task.file)
    if sig then
        local idx = backup_index()
        idx:saveSetting(task.file, sig)
        idx:flush()
    end
end

--- Die gesicherten Einstellungs-Dateien von src nach dst kopieren (nur die aus der Liste oben).
-- @return Anzahl kopierter Dateien/Ordner, oder nil wenn etwas nicht kopiert werden konnte
local function copy_settings(src_dir, dst_dir)
    local util = require("util")
    util.makePath(dst_dir)
    local n = 0
    for _, rel in ipairs(DriveLibrary.SETTINGS_FILES) do
        local src = src_dir .. "/" .. rel
        if lfs.attributes(src, "mode") == "file" then
            local dst = dst_dir .. "/" .. rel
            util.makePath(dst:match("^(.*)/[^/]+$"))
            if not Sdr.copyFile(src, dst) then return nil end
            n = n + 1
        end
    end
    for _, rel in ipairs(DriveLibrary.SETTINGS_DIRS) do
        local src = src_dir .. "/" .. rel
        if Sdr.isDir(src) then
            util.makePath((dst_dir .. "/" .. rel):match("^(.*)/[^/]+$"))
            if not Sdr.copyDir(src, dst_dir .. "/" .. rel, true) then return nil end
            n = n + 1
        end
    end
    return n
end
DriveLibrary.copySettings = copy_settings

function DriveLibrary.backupStage() return DataStorage:getDataDir() .. "/cache/drivelibrary/settings-backup" end

--- Einstellungen in einen eigenen Ordner kopieren (fester Stand fuers Hochladen), ohne Anmeldedaten
function DriveLibrary:settingsBackupTask()
    local data = DataStorage:getDataDir()
    local stage = DriveLibrary.backupStage()
    pcall(function() G_reader_settings:flush() end)
    if Sdr.isDir(stage) then Sdr.remove(stage) end
    local n = copy_settings(data, stage)
    local ok, clean, removed = pcall(Secrets.cleanDir, stage)
    if not ok or not clean then
        logger.warn("DriveLibrary: settings backup skipped, could not remove sign-in data")
        n = nil
    else
        logger.info("DriveLibrary: sign-in data left out of the settings backup:", #removed)
    end
    if not n or n == 0 then
        Sdr.remove(stage)
        return nil
    end
    return {
        kind = "settingsbackup", quiet = true, key = "settings", stage = stage, date = os.date("%Y-%m-%d"),
        root_name = self:folderName(), backup_folder = DriveLibrary.BACKUP_FOLDER, keep = DriveLibrary.SETTINGS_KEEP,
    }
end

Job.on_settings_backed = function(task)
    settings().settings_backup_last = os.time()
    if task.stage then Sdr.remove(task.stage) end
end

local SETTINGS_GAP = { daily = 20 * 3600, weekly = 6 * 24 * 3600 }

--- Von selbst: Buecher sichern, Einstellungen sichern, offene Verschiebungen nach Drive nachholen.
-- force: Pause zwischen zwei Pruefungen ignorieren (nach einem vollen Lauf, oder "Jetzt sichern")
function DriveLibrary.autoRun(force)
    local self = DriveLibrary.instance
    if not self or Job.isRunning() or not Api.credentials() then return end
    if not force and os.time() - (DriveLibrary.last_auto or 0) < DriveLibrary.AUTO_GAP then return end
    -- Gleich geht es vielleicht zum PC: nichts Neues anfangen, spaeter noch einmal schauen
    if usb_question_open() then
        DriveLibrary.usb_retry = DriveLibrary.usb_retry or function() DriveLibrary.autoRun(DriveLibrary.usb_retry_force) end
        DriveLibrary.usb_retry_force = force
        UIManager:unschedule(DriveLibrary.usb_retry)
        UIManager:scheduleIn(DriveLibrary.USB_WAIT, DriveLibrary.usb_retry)
        return
    end
    local s = settings()
    local charging, net = is_charging(), online()
    -- WLAN nur am Ladekabel selbst einschalten, und nie, wenn es von Hand ausgeschaltet wurde
    if not net and (not charging or wifi_off_by_user()) then return end
    DriveLibrary.last_auto = os.time()
    local tasks = {}
    for _, m in ipairs(s.pending_moves or {}) do tasks[#tasks + 1] = m end
    if (s.backup_new == "charging" and charging) or (s.backup_new == "wifi" and net) then
        for _, task in ipairs(self:backupTasks(DriveLibrary.BACKUP_BATCH)) do tasks[#tasks + 1] = task end
    end
    local gap = SETTINGS_GAP[s.settings_backup or ""]
    if gap and charging and os.time() - (s.settings_backup_last or 0) >= gap then
        local task = self:settingsBackupTask()
        if task then tasks[#tasks + 1] = task end
    end
    if #tasks == 0 then return end
    with_wifi(function() Job.add(tasks) end)
end

function DriveLibrary:backupNow()
    if not self:checkCredentials() then return end
    local tasks = self:backupTasks(DriveLibrary.BACKUP_BATCH * 5)
    if #tasks == 0 then
        UIManager:show(InfoMessage:new{ text = T("backup_nothing") })
        return
    end
    for _, t in ipairs(tasks) do t.quiet = false end
    self:startJobs(tasks)
end

function DriveLibrary:settingsBackupNow()
    if not self:checkCredentials() then return end
    local task = self:settingsBackupTask()
    if not task then return end
    task.quiet = false
    self:startJobs({ task })
end

-- ── Einstellungen aus Drive zurueckspielen ───────────────────────────────────────────────────────
-- KOReader schreibt seine Einstellungen beim Beenden selbst. Darum werden die Dateien erst ganz am
-- Ende eingesetzt (nach Device:exit, wenn KOReader alles gespeichert hat), dann startet KOReader neu.
-- Vorher kommt der aktuelle Stand nach drivelibrary/before-restore, damit man zurueck kann.
local function restore_stage() return Api.credentialsDir() .. "/restore" end
local function before_restore_dir() return Api.credentialsDir() .. "/before-restore" end
DriveLibrary.restoreStage = restore_stage
DriveLibrary.beforeRestoreDir = before_restore_dir

--- Gesicherte Staende in Drive (neueste zuerst). @return Liste { name, id } oder nil, Fehler
function DriveLibrary:restoreList()
    local root, err = Api.ensureFolder("root", self:folderName(), false)
    if not root then return err == "not_found" and {} or nil, err end
    local base, berr = Api.ensureFolder(root, DriveLibrary.BACKUP_FOLDER, false)
    if not base then return berr == "not_found" and {} or nil, berr end
    local files, lerr = Api.list(base)
    if not files then return nil, lerr end
    local out = {}
    for _, f in ipairs(files) do
        if f.mimeType == Api.FOLDER_MIME and f.name:match("^%d%d%d%d%-%d%d%-%d%d$") then
            out[#out + 1] = { name = f.name, id = f.id }
        end
    end
    table.sort(out, function(a, b) return a.name > b.name end)
    return out
end

local function date_text(name)
    local y, m, d = name:match("^(%d+)%-(%d+)%-(%d+)$")
    return y and (d .. "." .. m .. "." .. y) or name
end

function DriveLibrary:chooseRestore()
    if not self:checkCredentials() then return end
    local NetworkMgr = require("ui/network/manager")
    NetworkMgr:runWhenOnline(function()
        local list, err = self:restoreList()
        if not list then
            UIManager:show(InfoMessage:new{ text = self:errorText(err) })
            return
        end
        if #list == 0 then
            UIManager:show(InfoMessage:new{ text = T("restore_none") })
            return
        end
        local ButtonDialog = require("ui/widget/buttondialog")
        local dialog
        local buttons = {}
        for _, entry in ipairs(list) do
            buttons[#buttons + 1] = { {
                text = date_text(entry.name),
                callback = function()
                    UIManager:close(dialog)
                    self:confirmRestore(entry)
                end,
            } }
        end
        buttons[#buttons + 1] = { { text = T("abort"), callback = function() UIManager:close(dialog) end } }
        dialog = ButtonDialog:new{ title = T("restore_choose"), buttons = buttons }
        UIManager:show(dialog)
    end)
end

function DriveLibrary:restoreTask(entry)
    return { kind = "settingsrestore", key = "restore", folder_id = entry.id, date = entry.name, dest = restore_stage() }
end

function DriveLibrary:confirmRestore(entry)
    UIManager:show(ConfirmBox:new{
        text = T("restore_confirm", date_text(entry.name)),
        ok_text = T("restore_ok"),
        ok_callback = function()
            Sdr.remove(restore_stage())
            self:startJobs({ self:restoreTask(entry) })
        end,
    })
end

--- Alle Dateien im heruntergeladenen Stand, die zurueckgespielt werden duerfen (nur die Liste oben)
local function restore_allowed(rel)
    for _, f in ipairs(DriveLibrary.SETTINGS_FILES) do
        if rel == f then return true end
    end
    for _, d in ipairs(DriveLibrary.SETTINGS_DIRS) do
        if rel:sub(1, #d + 1) == d .. "/" then return true end
    end
    return false
end
DriveLibrary.restoreAllowed = restore_allowed

local function count_allowed(dir, prefix, n)
    n = n or 0
    for e in lfs.dir(dir) do
        if e ~= "." and e ~= ".." then
            local p, rel = dir .. "/" .. e, prefix and (prefix .. "/" .. e) or e
            local m = lfs.attributes(p, "mode")
            if m == "directory" then
                n = count_allowed(p, rel, n)
            elseif m == "file" and restore_allowed(rel) then
                n = n + 1
            end
        end
    end
    return n
end

--- Beim Beenden von KOReader (auch fuer die USB-Verbindung): erst den Hintergrund-Prozess beenden, dann
--- KOReader speichern lassen, dann einen vorgemerkten Stand einsetzen.
function DriveLibrary.installExitHook()
    local Device = require("device")
    if Device._gdl_exit_hooked then return end
    Device._gdl_exit_hooked = true
    local orig = Device.exit
    Device.exit = function(dev, ...)
        local ok_j, jerr = pcall(Job.shutdown)
        if not ok_j then logger.err("DriveLibrary: shutdown failed", tostring(jerr)) end
        local own = G_reader_settings and G_reader_settings:readSetting(SETTINGS_KEY)
        orig(dev, ...)
        local pending = DriveLibrary.pending_restore
        if pending then
            DriveLibrary.pending_restore = nil
            local ok, err = pcall(DriveLibrary.applyRestore, pending, DriveLibrary.restore_data_dir, own) -- data_dir nur in Tests gesetzt
            if not ok then logger.err("DriveLibrary: restore failed", tostring(err)) end
        end
    end
end

--- Den Stand in stage beim naechsten Beenden einsetzen. @return true oder nil, Fehlerschluessel
function DriveLibrary.armRestore(stage)
    if not Sdr.isDir(stage) or count_allowed(stage) == 0 then return nil, "restore_empty" end
    DriveLibrary.pending_restore = stage
    return true
end

function DriveLibrary.disarmRestore()
    local stage = DriveLibrary.pending_restore
    DriveLibrary.pending_restore = nil
    if stage then Sdr.remove(stage) end
end

--- Einsetzen (laeuft beim Beenden, nachdem KOReader alles gespeichert hat).
-- data_dir nur fuer Tests; sonst der KOReader-Ordner. own: die Einstellungen dieses Plugins, die bleiben.
-- @return true oder nil, Fehler
function DriveLibrary.applyRestore(stage, data_dir, own)
    local data = data_dir or DataStorage:getDataDir()
    -- 1. Aktuellen Stand beiseitelegen. Klappt das nicht, wird nichts ersetzt.
    local before = data_dir and (data .. "/drivelibrary/before-restore") or before_restore_dir()
    local tmp = before .. ".new"
    Sdr.remove(tmp)
    if not copy_settings(data, tmp) then
        Sdr.remove(tmp)
        return nil, "before"
    end
    Sdr.remove(before)
    if not os.rename(tmp, before) then return nil, "before" end
    -- Anmeldungen kommen nie aus der Sicherung (aeltere Staende koennen welche enthalten), die jetzigen bleiben
    local ok_s, clean = pcall(Secrets.cleanDir, stage)
    if not ok_s or not clean then return nil, "secrets" end
    local ok_k, kept = pcall(Secrets.keepFrom, before, stage, DriveLibrary.SETTINGS_DIRS)
    if not ok_k or not kept then return nil, "secrets" end
    -- 2. Dateien und Ordner aus dem Stand einsetzen
    local util = require("util")
    for _, rel in ipairs(DriveLibrary.SETTINGS_FILES) do
        local src = stage .. "/" .. rel
        if lfs.attributes(src, "mode") == "file" then
            local dst = data .. "/" .. rel
            util.makePath(dst:match("^(.*)/[^/]+$"))
            if Sdr.copyFile(src, dst .. ".restore") then
                os.rename(dst .. ".restore", dst)
            else
                os.remove(dst .. ".restore")
                logger.warn("DriveLibrary: restore skipped", rel)
            end
        end
    end
    for _, rel in ipairs(DriveLibrary.SETTINGS_DIRS) do
        local src = stage .. "/" .. rel
        if Sdr.isDir(src) then
            util.makePath((data .. "/" .. rel):match("^(.*)/[^/]+$"))
            if not Sdr.copyDir(src, data .. "/" .. rel, true) then logger.warn("DriveLibrary: restore skipped", rel) end
        end
    end
    -- 3. Die eigenen Einstellungen dieses Plugins bleiben wie jetzt (offene Verschiebungen, Zeitpunkte)
    local reader = data .. "/settings.reader.lua"
    if own ~= nil and lfs.attributes(stage .. "/settings.reader.lua", "mode") == "file" then
        local s = require("luasettings"):open(reader)
        s:saveSetting(SETTINGS_KEY, own)
        s:flush()
    end
    Sdr.remove(stage)
    logger.info("DriveLibrary: settings restored")
    return true
end

--- Nach dem Herunterladen: einsetzen vormerken und neu starten (oder abbrechen)
function DriveLibrary:askRestart(stage)
    local ok, err = DriveLibrary.armRestore(stage)
    if not ok then
        Sdr.remove(stage)
        UIManager:show(InfoMessage:new{ text = T(err) })
        return
    end
    UIManager:show(ConfirmBox:new{
        text = T("restore_restart"),
        ok_text = T("restart"),
        cancel_text = T("abort"),
        ok_callback = function() UIManager:restartKOReader() end,
        cancel_callback = function() DriveLibrary.disarmRestore() end,
    })
end

--- Den Stand von vor dem letzten Zurueckspielen wieder einsetzen (ohne WLAN)
function DriveLibrary:undoRestore()
    local before = before_restore_dir()
    if not Sdr.isDir(before) then return end
    UIManager:show(ConfirmBox:new{
        text = T("restore_undo_confirm"),
        ok_text = T("restore_ok"),
        ok_callback = function()
            local stage = restore_stage()
            Sdr.remove(stage)
            if not Sdr.copyDir(before, stage, true) then
                UIManager:show(InfoMessage:new{ text = T("restore_empty") })
                return
            end
            self:askRestart(stage)
        end,
    })
end

Job.on_settings_restored = function(task)
    if DriveLibrary.instance then
        UIManager:nextTick(function() DriveLibrary.instance:askRestart(task.dest) end)
    end
end

function DriveLibrary:onCharging()
    UIManager:scheduleIn(20, function() DriveLibrary.autoRun() end)
end

function DriveLibrary:onNetworkConnected()
    UIManager:scheduleIn(10, function() DriveLibrary.autoRun() end)
end

-- ── Verschieben und Umbenennen (3): Geraet und Drive bleiben gleich ───────────────────────────────
local function base_name(path) return path:match("([^/]+)/*$") end

--- Ein Buch oder Ordner auf dem Geraet verschieben, wie KOReaders Dateimanager es tut (Lesedaten,
--- Verlauf, Sammlungen), ohne dass Drive noch einmal angestossen wird. @return true oder nil, Grund
function DriveLibrary.moveLocal(from, to)
    if lfs.attributes(to, "mode") then return nil, "local_exists" end
    local is_file = lfs.attributes(from, "mode") == "file"
    require("util").makePath(to:match("^(.*)/[^/]+$"))
    if not os.rename(from, to) then return nil, "local_move" end
    local DocSettings = require("docsettings")
    local ReadHistory = require("readhistory")
    local ok_c, ReadCollection = pcall(require, "readcollection")
    if is_file then
        pcall(DocSettings.updateLocation, from, to)
        pcall(ReadHistory.updateItem, ReadHistory, from, to)
        if ok_c then pcall(ReadCollection.updateItem, ReadCollection, from, to) end
        local ok_b, BIM = pcall(require, "bookinfomanager")
        if ok_b and BIM and BIM.deleteBookInfo then pcall(BIM.deleteBookInfo, BIM, from) end
    else
        pcall(ReadHistory.updateItemsByPath, ReadHistory, from, to)
        if ok_c then pcall(ReadCollection.updateItemsByPath, ReadCollection, from, to) end
    end
    return true
end

--- Sicherheitskopie der Lesedaten (ausgelagerte Buecher) mitziehen
function DriveLibrary:moveArchive(from_rel, from_name, to_rel, to_name, is_folder)
    local data = DataStorage:getDataDir()
    local a, b
    if is_folder then
        a = Sdr.archivePath(data, from_rel, "x.cbz"):match("^(.*)/[^/]+$") .. "/" .. from_name
        b = Sdr.archivePath(data, to_rel, "x.cbz"):match("^(.*)/[^/]+$") .. "/" .. to_name
    else
        a, b = Sdr.archivePath(data, from_rel, from_name), Sdr.archivePath(data, to_rel, to_name)
    end
    if Sdr.isDir(a) and not lfs.attributes(b, "mode") then
        require("util").makePath(b:match("^(.*)/[^/]+$"))
        os.rename(a, b)
    end
end

local function same_list(x, y)
    if #x ~= #y then return false end
    for i = 1, #x do if x[i] ~= y[i] then return false end end
    return true
end

function DriveLibrary:moveTask(from_rel, from_name, to_rel, to_name, local_follow)
    return {
        kind = "remotemove", quiet = not local_follow, root_name = self:folderName(),
        from_rel = from_rel, from_name = from_name, to_rel = to_rel, to_name = to_name,
        local_follow = local_follow or nil,
        key = table.concat(from_rel, "/") .. "/" .. from_name .. ">" .. table.concat(to_rel, "/") .. "/" .. to_name,
    }
end

--- Auf dem Geraet wurde verschoben oder umbenannt (KOReaders Dateimanager): Drive nachziehen.
function DriveLibrary:onLocalMoved(from, to)
    if not Api.credentials() then return end
    local name = base_name(from)
    local dest = to
    if lfs.attributes(to, "mode") == "directory" and lfs.attributes(to .. "/" .. name, "mode") and not lfs.attributes(from, "mode") then
        dest = to .. "/" .. name -- in einen Ordner verschoben
    end
    local mode = lfs.attributes(dest, "mode")
    if not mode then return end
    if mode == "file" and not self:isBook(name) then return end
    local from_rel, from_name = self:relParts(from)
    local to_rel, to_name = self:relParts(dest)
    if not from_rel or not to_rel then return end -- ausserhalb der Bibliothek: Drive bleibt
    if same_list(from_rel, to_rel) and from_name == to_name then return end
    self:moveArchive(from_rel, from_name, to_rel, to_name, mode == "directory")
    local task = self:moveTask(from_rel, from_name, to_rel, to_name, false)
    local s = settings()
    s.pending_moves = s.pending_moves or {}
    table.insert(s.pending_moves, task)
    if not online() and wifi_off_by_user() then return end -- bleibt gemerkt, autoRun holt es nach
    with_wifi(function() Job.add({ task }) end)
end

local function drop_pending(task)
    local s = settings()
    for i = #(s.pending_moves or {}), 1, -1 do
        if s.pending_moves[i].key == task.key then table.remove(s.pending_moves, i) end
    end
    if s.pending_moves and #s.pending_moves == 0 then s.pending_moves = nil end
end

--- In der Cloud-Ansicht verschoben/umbenannt: Drive ist erledigt, jetzt das Geraet nachziehen.
-- @return true, oder false und Fehlerschluessel
Job.on_remote_moved = function(task, result)
    drop_pending(task)
    if not task.local_follow then return true end
    local self = DriveLibrary.instance
    local root = self:rootDir()
    local function path(rel, name)
        local p = root
        for _, x in ipairs(rel) do p = p .. "/" .. x end
        return p .. "/" .. name
    end
    local from, to = path(task.from_rel, task.from_name), path(task.to_rel, task.to_name)
    local is_folder = result.is_folder
    if lfs.attributes(from, "mode") then
        local ok, why = DriveLibrary.moveLocal(from, to)
        if not ok then return false, why end
        if not is_folder then Sdr.removeEmptyParents(from:match("^(.*)/[^/]+$"), root) end
    end
    self:moveArchive(task.from_rel, task.from_name, task.to_rel, task.to_name, is_folder)
    refresh_file_manager()
    return true
end

Job.on_remote_move_failed = function(task, result)
    -- Ein echter Konflikt (Name schon da) wird nicht ewig wiederholt; Netzfehler schon
    if result and (result.err == "exists_drive" or result.err == "move_into_self") then drop_pending(task) end
end

--- Aus der Cloud-Ansicht: in Drive verschieben/umbenennen, danach auf dem Geraet genauso.
function DriveLibrary:moveInCloud(from_rel, from_name, to_rel, to_name, is_folder)
    if same_list(from_rel, to_rel) and from_name == to_name then return end
    if is_folder then
        local inside = {}
        for i, x in ipairs(from_rel) do inside[i] = x end
        inside[#inside + 1] = from_name
        local into_self = #to_rel >= #inside
        for i = 1, #inside do if to_rel[i] ~= inside[i] then into_self = false end end
        if into_self then
            UIManager:show(InfoMessage:new{ text = T("move_into_self") })
            return
        end
    end
    local root = self:rootDir()
    local function path(rel, name)
        local p = root
        for _, x in ipairs(rel) do p = p .. "/" .. x end
        return p .. "/" .. name
    end
    local open = self:openFile()
    local from = path(from_rel, from_name)
    if open and (open == from or open:sub(1, #from + 1) == from .. "/") then
        UIManager:show(InfoMessage:new{ text = T("in_reader_open") })
        return
    end
    if lfs.attributes(from, "mode") and lfs.attributes(path(to_rel, to_name), "mode") then
        UIManager:show(InfoMessage:new{ text = T("local_exists") })
        return
    end
    self:startJobs({ self:moveTask(from_rel, from_name, to_rel, to_name, true) })
end

--- KOReaders Dateimanager verschiebt und benennt alles ueber FileManager:moveFile (Ausschneiden/Einfuegen,
--- Umbenennen, Auswahl verschieben). Danach Drive nachziehen.
function DriveLibrary.installMoveHook()
    local ok, FileManager = pcall(require, "apps/filemanager/filemanager")
    if not ok or type(FileManager) ~= "table" or FileManager._gdl_move_hooked then return end
    FileManager._gdl_move_hooked = true
    local orig = FileManager.moveFile
    FileManager.moveFile = function(fm, from, to, ...)
        local res = orig(fm, from, to, ...)
        if res and DriveLibrary.instance then
            local ok_m, err = pcall(DriveLibrary.instance.onLocalMoved, DriveLibrary.instance, from, to)
            if not ok_m then logger.warn("DriveLibrary: move hook", tostring(err)) end
        end
        return res
    end
end

-- ── Beim Lesen ───────────────────────────────────────────────────────────────────────────────────
--- Naechsten Band vorladen: einmal pro Buch, sobald 85 % gelesen sind (nur mit WLAN, still im Hintergrund).
DriveLibrary.PREFETCH_AT = 0.85
DriveLibrary.PREFETCH_RETRY = 120
DriveLibrary.PREFETCH_TRIES = 3
-- Vorladen fehlgeschlagen (kein WLAN zustande gekommen, Auftrag nicht gestartet, Netzfehler):
-- spaeter noch einmal, hoechstens PREFETCH_TRIES Versuche pro Buch
Job.on_next_failed = function(task) DriveLibrary.prefetch_pending = task.file end

function DriveLibrary:onPageUpdate(pageno)
    if not settings().prefetch_next then return end
    local doc = self.ui and self.ui.document
    if not doc or not doc.file or type(pageno) ~= "number" then return end
    if self.prefetch_done then
        if DriveLibrary.prefetch_pending ~= doc.file or (self.prefetch_tries or 0) >= DriveLibrary.PREFETCH_TRIES
                or os.time() < (self.prefetch_retry or 0) or Job.isRunning() then return end
        self.prefetch_done = false
    end
    local ok, total = pcall(doc.getPageCount, doc)
    if not ok or not total or total < 2 or pageno / total < DriveLibrary.PREFETCH_AT then return end
    local parts, name = self:relParts(doc.file)
    if not parts or not self:isBook(name) or not Api.credentials() then self.prefetch_done = true return end
    -- Erst ohne Netz schauen: liegt der naechste Band schon auf dem Geraet, ist nichts zu tun
    local count = settings().prefetch_count == 2 and 2 or 1
    if self:nextIsLocal(doc.file, parts, name, count) then self.prefetch_done = true return end
    self.prefetch_done = true
    self.prefetch_tries = (self.prefetch_tries or 0) + 1
    self.prefetch_retry = os.time() + DriveLibrary.PREFETCH_RETRY
    DriveLibrary.prefetch_pending = doc.file -- bleibt stehen, falls das WLAN nicht zustande kommt
    local task = {
        kind = "next", quiet = true, file = doc.file, rel = parts, name = name, root_name = self:folderName(),
        dir = doc.file:match("^(.*)/[^/]+$"), exts = book_exts(), count = count,
    }
    with_wifi(function()
        DriveLibrary.prefetch_pending = nil
        Job.add({ task })
    end)
end

--- Naechster Band laut Ordner auf dem Geraet: Buecher dort plus ausgelagerte (Sicherheitskopien der .sdr),
--- natuerlich sortiert. @return true, wenn der direkt folgende Band schon auf dem Geraet liegt
function DriveLibrary:nextIsLocal(file, parts, name, count)
    count = count or 1
    local dir = file:match("^(.*)/[^/]+$")
    local function stem(n) return (n:gsub("%.[^.]+$", "")) end
    local function key(n) return (n:lower():gsub("%d+", function(d) return string.rep("0", 12 - #d) .. d end)) end
    local entries = {}
    for f in lfs.dir(dir) do
        if f:sub(1, 1) ~= "." and self:isBook(f) and lfs.attributes(dir .. "/" .. f, "mode") == "file" then
            entries[stem(f)] = "local"
        end
    end
    local arch = Sdr.archivePath(DataStorage:getDataDir(), parts, "x.cbz"):match("^(.*)/[^/]+$")
    if arch and lfs.attributes(arch, "mode") == "directory" then
        for f in lfs.dir(arch) do
            local st = f:match("^(.*)%.sdr$")
            if st and not entries[st] then entries[st] = "cloud" end
        end
    end
    local list = {}
    for st in pairs(entries) do list[#list + 1] = st end
    table.sort(list, function(a, b) return key(a) < key(b) end)
    for i, st in ipairs(list) do
        if st == stem(name) then
            -- nur sicher, wenn alle gewuenschten Folgebaende bekannt und auf dem Geraet sind
            for k = 1, count do
                if entries[list[i + k] or ""] ~= "local" then return false end
            end
            return true
        end
    end
    return false
end

-- Nach dem Lesen: automatisch auslagern, Lesestand sichern oder fragen (je nach Einstellung)
function DriveLibrary:onCloseDocument()
    local s = settings()
    if not (s.ask_after_finish or s.auto_offload or s.sync_sdr) then return end
    local doc = self.ui and self.ui.document
    local file = doc and doc.file
    if not file or not self.ui.doc_settings then return end
    local summary = self.ui.doc_settings:readSetting("summary")
    local complete = type(summary) == "table" and summary.status == "complete"
    local parts, name = self:relParts(file)
    if not parts or not self:isBook(name) or not Api.credentials() then return end
    local root_name = self:folderName()
    local plugin = self
    -- Erst nach dem Schliessen und kurz warten: KOReader speichert den Lesestand beim Schliessen
    if complete and s.auto_offload then
        UIManager:scheduleIn(3, function()
            local task = plugin:offloadTask(file, parts, name, root_name)
            task.quiet = true
            with_wifi(function() Job.add({ task }) end)
        end)
        return
    end
    if s.sync_sdr and not (complete and s.ask_after_finish) then
        UIManager:scheduleIn(3, function()
            with_wifi(function()
                Job.add({ { kind = "syncsdr", quiet = true, file = file, rel = parts, name = name, root_name = root_name,
                    sdr = Sdr.localDir(file) } })
            end)
        end)
    end
    if not (complete and s.ask_after_finish) then return end
    UIManager:scheduleIn(0.5, function()
        UIManager:show(ConfirmBox:new{
            text = T("offload_ask_finished", name),
            ok_text = T("offload"),
            ok_callback = function()
                plugin:startJobs({ plugin:offloadTask(file, parts, name, root_name) })
            end,
        })
    end)
end

-- ── Menue ────────────────────────────────────────────────────────────────────────────────────────
function DriveLibrary:addToMainMenu(menu_items)
    menu_items.drivelibrary = {
        text = T("menu_title"),
        sorting_hint = "tools",
        sub_item_table = {
            {
                text_func = function() return Job.statusText() end,
                gdl_status = true,
                keep_menu_open = true,
                enabled_func = function() return Job.isRunning() end,
                callback = function() self:confirmCancel() end,
                separator = true,
            },
            { text = T("open_cloud"), callback = function() self:openCloud() end },
            {
                text_func = function()
                    local n = #self:selectedBooks()
                    return n > 0 and T("offload_selected_n", n) or T("offload_selected")
                end,
                enabled_func = function() return #self:selectedBooks() > 0 end,
                callback = function() self:offloadSelected() end,
                separator = true,
            },
            {
                text = T("settings"),
                sub_item_table = {
                    {
                        text_func = function() return T("set_root", self:rootDir()) end,
                        keep_menu_open = true,
                        callback = function()
                            UIManager:show(PathChooser:new{
                                select_directory = true,
                                select_file = false,
                                path = self:rootDir(),
                                onConfirm = function(dir) settings().root_dir = dir end,
                            })
                        end,
                    },
                    {
                        text_func = function() return T("set_folder", self:folderName()) end,
                        keep_menu_open = true,
                        callback = function() self:editFolderName() end,
                    },
                    {
                        text = T("set_ask"),
                        help_text = T("set_ask_help"),
                        checked_func = function() return settings().ask_after_finish == true end,
                        enabled_func = function() return not settings().auto_offload end,
                        callback = function() settings().ask_after_finish = not settings().ask_after_finish end,
                    },
                    {
                        text = T("set_auto_offload"),
                        help_text = T("set_auto_offload_help"),
                        checked_func = function() return settings().auto_offload == true end,
                        callback = function() settings().auto_offload = not settings().auto_offload end,
                    },
                    {
                        text = T("set_prefetch"),
                        help_text = T("set_prefetch_help"),
                        checked_func = function() return settings().prefetch_next == true end,
                        sub_item_table = {
                            {
                                text = T("prefetch_off"),
                                radio = true,
                                checked_func = function() return not settings().prefetch_next end,
                                callback = function() settings().prefetch_next = nil end,
                            },
                            {
                                text = T("prefetch_one"),
                                radio = true,
                                checked_func = function() return settings().prefetch_next == true and settings().prefetch_count ~= 2 end,
                                callback = function() settings().prefetch_next = true; settings().prefetch_count = 1 end,
                            },
                            {
                                text = T("prefetch_two"),
                                radio = true,
                                checked_func = function() return settings().prefetch_next == true and settings().prefetch_count == 2 end,
                                callback = function() settings().prefetch_next = true; settings().prefetch_count = 2 end,
                            },
                        },
                    },
                    {
                        text = T("set_sync_sdr"),
                        help_text = T("set_sync_sdr_help"),
                        checked_func = function() return settings().sync_sdr == true end,
                        callback = function() settings().sync_sdr = not settings().sync_sdr end,
                    },
                    {
                        text_func = function()
                            local m = settings().backup_new
                            return T("set_backup", m == "charging" and T("when_charging") or m == "wifi" and T("when_wifi") or T("off"))
                        end,
                        help_text = T("set_backup_help"),
                        sub_item_table = {
                            { text = T("off"), radio = true, checked_func = function() return not settings().backup_new end,
                              callback = function() settings().backup_new = nil end },
                            { text = T("when_charging"), radio = true, checked_func = function() return settings().backup_new == "charging" end,
                              callback = function() settings().backup_new = "charging" end },
                            { text = T("when_wifi"), radio = true, checked_func = function() return settings().backup_new == "wifi" end,
                              callback = function() settings().backup_new = "wifi" end, separator = true },
                            { text = T("backup_now"), keep_menu_open = true, callback = function() self:backupNow() end },
                        },
                    },
                    {
                        text_func = function()
                            local m = settings().settings_backup
                            return T("set_settings_backup", m == "daily" and T("daily") or m == "weekly" and T("weekly") or T("off"))
                        end,
                        help_text = T("set_settings_backup_help"),
                        sub_item_table = {
                            { text = T("off"), radio = true, checked_func = function() return not settings().settings_backup end,
                              callback = function() settings().settings_backup = nil end },
                            { text = T("daily"), radio = true, checked_func = function() return settings().settings_backup == "daily" end,
                              callback = function() settings().settings_backup = "daily" end },
                            { text = T("weekly"), radio = true, checked_func = function() return settings().settings_backup == "weekly" end,
                              callback = function() settings().settings_backup = "weekly" end, separator = true },
                            { text = T("settings_backup_now"), keep_menu_open = true, callback = function() self:settingsBackupNow() end },
                            { text = T("restore_load"), keep_menu_open = true, callback = function() self:chooseRestore() end },
                            { text = T("restore_undo"), keep_menu_open = true,
                              enabled_func = function() return Sdr.isDir(DriveLibrary.beforeRestoreDir()) end,
                              callback = function() self:undoRestore() end },
                        },
                    },
                    {
                        text = T("check_login"),
                        keep_menu_open = true,
                        callback = function() self:checkLogin() end,
                    },
                },
                separator = true,
            },
            {
                text = T("about"),
                keep_menu_open = true,
                callback = function() UIManager:show(InfoMessage:new{ text = T("about_text") }) end,
            },
        },
    }
end

function DriveLibrary:editFolderName()
    local dialog
    dialog = InputDialog:new{
        title = T("set_folder_title"),
        input = self:folderName(),
        buttons = { {
            { text = T("abort"), id = "close", callback = function() UIManager:close(dialog) end },
            {
                text = "OK",
                is_enter_default = true,
                callback = function()
                    local v = dialog:getInputText():gsub("^%s+", ""):gsub("%s+$", "")
                    if v ~= "" then settings().folder_name = v end
                    UIManager:close(dialog)
                end,
            },
        } },
    }
    UIManager:show(dialog)
    dialog:onShowKeyboard()
end

function DriveLibrary:confirmCancel()
    if not Job.isRunning() then return end
    UIManager:show(ConfirmBox:new{
        text = T("cancel_q", Job.currentName()),
        ok_text = T("abort"),
        cancel_text = T("continue"),
        ok_callback = function() Job.cancel() end,
    })
end

return DriveLibrary
