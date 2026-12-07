-- Drive-Bibliothek: Anmeldedaten aus der Einstellungs-Sicherung heraushalten.
-- Vor dem Hochladen werden Anmeldungen, Passwoerter und Schluessel aus der Kopie entfernt. Beim
-- Zurueckspielen bleiben die Anmeldungen, die jetzt auf dem Geraet sind.
-- Einstellungsdateien werden als reine Daten gelesen (leere Umgebung), Patches nie ausgefuehrt.
local lfs = require("libs/libkoreader-lfs")

local Secrets = {}

local KEY_PARTS = { "token", "passw", "passphrase", "secret", "apikey", "anonkey", "userkey", "accesskey", "privatekey",
    "authkey", "clientkey", "licensekey", "cookie", "credential", "email", "username", "userid", "authorization", "sessionid", "bearer" }
local KEY_EXACT = { auth = true, login = true, pass = true, pwd = true, pin = true, oauth = true, jwt = true, account = true, accounts = true }

--- Klingt der Name eines Eintrags nach Anmeldedaten?
function Secrets.isSecretKey(key)
    if type(key) ~= "string" then return false end
    local k = key:lower():gsub("[^%w]", "")
    if KEY_EXACT[k] then return true end
    for _, part in ipairs(KEY_PARTS) do
        if k:find(part, 1, true) then return true end
    end
    return false
end

local VALUE_PATTERNS = {
    "eyJ[%w_%-]+%.[%w_%-]+%.", "[Bb]earer [%w_%-%.]+", "://[^/@%s\"']*:[^/@%s\"']+@", "AIza[%w_%-]+", "ya29%.[%w_%-]+",
    "gh[pousr]_%w%w%w%w%w%w%w%w+", "github_pat_%w+", "GOCSPX%-[%w_%-]+", "%f[%w]sk%-[%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-]+",
    "[?&]token=[^&%s\"']+", "[?&]key=[^&%s\"']+", "[?&]api_?key=[^&%s\"']+", "[?&]password=[^&%s\"']+", "[?&]access_token=[^&%s\"']+",
}

--- Sieht ein Text nach Schluessel oder Passwort aus?
function Secrets.isSecretValue(value)
    if type(value) ~= "string" then return false end
    for _, p in ipairs(VALUE_PATTERNS) do
        if value:find(p) then return true end
    end
    return false
end

local function is_secret(k, v)
    if Secrets.isSecretValue(k) or Secrets.isSecretValue(v) then return true end
    return Secrets.isSecretKey(k) and type(v) ~= "boolean" and v ~= ""
end

--- Anmeldedaten aus einer Tabelle entfernen. @return Liste der Pfade { "readest_sync", "access_token" }
function Secrets.strip(t, found, path, seen)
    found, path, seen = found or {}, path or {}, seen or {}
    if seen[t] then return found end
    seen[t] = true
    local drop = {}
    for k, v in pairs(t) do
        local p = { unpack(path) }
        p[#p + 1] = k
        if is_secret(k, v) then
            drop[#drop + 1] = k
            found[#found + 1] = p
        elseif type(v) == "table" then
            Secrets.strip(v, found, p, seen)
        end
    end
    local n, in_list = #t, {}
    for _, k in ipairs(drop) do
        if type(k) == "number" and k % 1 == 0 and k >= 1 and k <= n then in_list[#in_list + 1] = k else t[k] = nil end
    end
    table.sort(in_list, function(a, b) return a > b end)
    for _, k in ipairs(in_list) do table.remove(t, k) end -- Listen ohne Luecken
    return found
end

local function read_file(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end

local function write_file(path, text)
    local f = io.open(path, "wb")
    if not f then return false end
    local ok = f:write(text)
    local closed = f:close()
    return ok and closed and true or false
end

--- Einstellungsdatei als Daten lesen. @return Tabelle oder nil
function Secrets.loadTable(path)
    local text = read_file(path)
    if not text then return nil end
    local fn = load(text, "settings", "t", {})
    if not fn then return nil end
    local ok, data = pcall(fn)
    return ok and type(data) == "table" and data or nil
end

--- Fortlaufende Listen (KOReaders LuaData, z. B. der Nachschlage-Verlauf: Name{...} Zeile fuer Zeile).
-- @return true, wenn die Datei lesbar ist und keine Anmeldedaten enthaelt
local function is_clean_log(path)
    local text = read_file(path)
    local fn = text and not Secrets.isSecretValue(text) and load(text, "log", "t", nil)
    if not fn then return false end
    local entries = {}
    setfenv(fn, setmetatable({}, { __index = function()
        return function(t) entries[#entries + 1] = t end
    end }))
    return pcall(fn) and #entries > 0 and #Secrets.strip(entries) == 0
end

local function save_table(path, data)
    return write_file(path, "return " .. require("dump")(data, nil, true) .. "\n")
end

local function is_code(rel) return rel:match("^patches/") or rel:match("^styletweaks/") end
local function is_settings(rel) return rel:match("%.lua$") and not is_code(rel) end

--- Alle Dateien unter dir (relative Pfade)
local function files_in(dir, prefix, out)
    out = out or {}
    for e in lfs.dir(dir) do
        if e ~= "." and e ~= ".." then
            local p, rel = dir .. "/" .. e, prefix and (prefix .. "/" .. e) or e
            local m = lfs.attributes(p, "mode")
            if m == "directory" then files_in(p, rel, out) elseif m == "file" then out[#out + 1] = rel end
        end
    end
    return out
end

--- Eine Datei, die nicht als Einstellungs-Tabelle bereinigt wird: darf sie ganz mit?
local function file_allowed(path, rel)
    local name = rel:match("[^/]+$")
    if name:match("%.sqlite3?$") then return true end
    if not is_code(rel) and Secrets.isSecretKey((name:gsub("%.[^.]*$", ""))) then return false end
    local text = read_file(path)
    if not text or Secrets.isSecretValue(text) then return false end
    if name:match("%.json$") then
        local ok, data = pcall(require("json").decode, text)
        if not ok or (type(data) == "table" and #Secrets.strip(data) > 0) then return false end
    end
    return true
end

--- Einen kopierten Stand bereinigen. Was sich nicht sicher lesen laesst, fliegt ganz raus.
-- @return true oder nil (dann darf der Stand nicht verwendet werden), Liste der entfernten Eintraege/Dateien (nur Namen)
function Secrets.cleanDir(dir)
    local removed = {}
    for _, rel in ipairs(files_in(dir)) do
        local path = dir .. "/" .. rel
        local keep = true
        if rel:match("%.old$") then
            keep = false -- aeltere Kopien von Einstellungsdateien
        elseif is_settings(rel) then
            local data = Secrets.loadTable(path)
            if not data then
                keep = is_clean_log(path)
            else
                local found = Secrets.strip(data)
                if #found > 0 then
                    if not save_table(path, data) then return nil end
                    for _, p in ipairs(found) do
                        local names = {}
                        for i, k in ipairs(p) do names[i] = Secrets.isSecretValue(k) and "?" or tostring(k) end
                        removed[#removed + 1] = rel .. ": " .. table.concat(names, ".")
                    end
                elseif Secrets.isSecretValue(read_file(path)) then -- z. B. in einem Kommentar
                    if not save_table(path, data) then return nil end
                end
            end
        else
            keep = file_allowed(path, rel)
        end
        if not keep then
            os.remove(path)
            if lfs.attributes(path, "mode") then return nil end
            removed[#removed + 1] = rel
        end
    end
    return true, removed
end

--- Eine Anmeldung vom Geraet in die Tabelle aus der Sicherung setzen. Fehlt dort schon der Abschnitt,
-- kommt der ganze Abschnitt vom Geraet, bei Listen die ganze Liste (sonst landet ein Passwort beim falschen Eintrag).
local function put_back(target, device, path)
    for i = 1, #path do
        local k = path[i]
        if i == #path or type(target[k]) ~= "table" or type(device[k]) ~= "table" or type(next(device[k])) == "number" then
            target[k] = device[k]
            return
        end
        target, device = target[k], device[k]
    end
end

local function copy_table(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = copy_table(v) end
    return c
end

--- Vor dem Einsetzen: die jetzigen Anmeldungen (device_dir) in den bereinigten Stand (stage) uebernehmen.
function Secrets.keepFrom(device_dir, stage, dirs)
    for _, rel in ipairs(files_in(device_dir)) do
        local src, dst = device_dir .. "/" .. rel, stage .. "/" .. rel
        local data = is_settings(rel) and Secrets.loadTable(src)
        if lfs.attributes(dst, "mode") == "file" then
            if data then
                local found = Secrets.strip(copy_table(data))
                local target = #found > 0 and Secrets.loadTable(dst)
                if target then
                    if type(found[1][1]) == "number" then target, found = data, {} end -- die Datei selbst ist eine Liste
                    for _, p in ipairs(found) do put_back(target, data, p) end
                    if not save_table(dst, target) then return nil end
                end
            elseif not is_settings(rel) and not file_allowed(src, rel) then
                if not write_file(dst, read_file(src) or "") then return nil end
            end
        elseif not rel:match("%.old$") then
            -- Ordner werden im Ganzen ersetzt: Dateien mit Schluesseln waeren sonst weg
            for _, d in ipairs(dirs) do
                if rel:sub(1, #d + 1) == d .. "/" and lfs.attributes(stage .. "/" .. d, "mode") == "directory" then
                    local secret
                    if is_settings(rel) then secret = not data and not is_clean_log(src) or data and #Secrets.strip(copy_table(data)) > 0
                    else secret = not file_allowed(src, rel) end
                    if secret then
                        require("util").makePath(dst:match("^(.*)/[^/]+$"))
                        if not write_file(dst, read_file(src) or "") then return nil end
                    end
                end
            end
        end
    end
    return true
end

return Secrets
