-- Xoercy.net | MAIN v5.9.27 | Performance r1
local G = _G
if type(getgenv) == "function" then
    local ok, environment = pcall(getgenv)
    if ok and type(environment) == "table" then G = environment end
end

for _, key in ipairs({ "__KzoyzOpus", "__GTFarm", "__AzzlCharkkTest" }) do
    local previous = G[key]
    if type(previous) == "table" then
        local cleanup = rawget(previous, "Cleanup")
        if type(cleanup) == "function" then pcall(cleanup) end
    end
    G[key] = nil
end

local Session = { Version = "5.9.27" }
G.__KzoyzOpus = Session
local function alive()
    return G.__KzoyzOpus == Session and not Session.Failed and not Session.Closed
end

-- Startup tampil sebelum modul game dan WindUI dimuat.
do (function()
    local gui, label
    local stageAt, dismissed = os.clock(), false
    Session.Stage = "Memulai Xoercy.net v5.9.27"

    function Session.GuiParent(fallback)
        if not fallback then
            local player = game:GetService("Players").LocalPlayer
            fallback = player and (player:FindFirstChildOfClass("PlayerGui") or player:FindFirstChild("PlayerGui"))
        end
        local root = fallback
        if type(gethui) == "function" then
            local ok, value = pcall(gethui)
            if ok and value then root = value end
        end
        if root then
            local probe = Instance.new("ScreenGui")
            local ok = pcall(function() probe.Parent = root end)
            pcall(function() probe:Destroy() end)
            if ok then return root end
        end
        assert(fallback, "PlayerGui belum tersedia; tunggu game selesai masuk")
        return fallback
    end

    local function draw(message)
        if dismissed then return end
        pcall(function()
            if not label then
                local parent = Session.GuiParent()
                gui = Instance.new("ScreenGui")
                gui.Name = "XoercyStartup"
                gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = false, true, 2000000
                gui.Parent = parent

                local frame = Instance.new("Frame")
                frame.AnchorPoint = Vector2.new(0.5, 1)
                frame.Position = UDim2.new(0.5, 0, 0.97, 0)
                frame.Size = UDim2.new(0.9, 0, 0, 150)
                frame.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
                frame.BorderSizePixel = 0
                frame.ClipsDescendants = true
                frame.Parent = gui
                Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
                local limit = Instance.new("UISizeConstraint", frame)
                limit.MaxSize = Vector2.new(440, 150)
                local stroke = Instance.new("UIStroke", frame)
                stroke.Color, stroke.Transparency = Color3.fromRGB(56, 189, 248), 0.6

                label = Instance.new("TextLabel")
                label.Position = UDim2.new(0, 16, 0, 14)
                label.Size = UDim2.new(1, -56, 1, -32)
                label.BackgroundTransparency, label.Font, label.TextSize = 1, Enum.Font.GothamMedium, 13
                label.TextColor3, label.TextWrapped = Color3.fromRGB(232, 238, 249), true
                label.TextXAlignment, label.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
                label.Parent = frame

                local close = Instance.new("TextButton")
                close.Size = UDim2.new(0, 30, 0, 30)
                close.Position = UDim2.new(1, -38, 0, 8)
                close.BackgroundColor3 = Color3.fromRGB(36, 45, 68)
                close.Font, close.TextSize = Enum.Font.GothamBold, 13
                close.TextColor3 = Color3.fromRGB(232, 238, 249)
                close.Text, close.Parent = "X", frame
                Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)
                close.MouseButton1Click:Connect(function() Session.CloseBoot() end)

                local track = Instance.new("Frame")
                track.Position, track.Size = UDim2.new(0, 0, 1, -4), UDim2.new(1, 0, 0, 4)
                track.BackgroundColor3, track.BorderSizePixel = Color3.fromRGB(36, 45, 68), 0
                track.Parent = frame
                local bar = Instance.new("Frame")
                bar.Size, bar.BorderSizePixel = UDim2.new(0.3, 0, 1, 0), 0
                bar.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
                bar.Parent = track
                pcall(function()
                    game:GetService("TweenService"):Create(bar,
                        TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                        { Position = UDim2.new(0.7, 0, 0, 0) }):Play()
                end)
            end
            label.Text = "Xoercy.net v5.9.27\n" .. tostring(message):sub(1, 1100)
        end)
    end

    -- Jeda berdasarkan waktu kerja (bukan jumlah item): scan jauh lebih cepat, layar tetap lancar.
    local sliceAt = os.clock()
    function Session.Breathe()
        if os.clock() - sliceAt >= 0.008 then
            task.wait()
            sliceAt = os.clock()
        end
    end

    function Session.Report(message)
        Session.Stage, stageAt = tostring(message), os.clock()
        draw(Session.Stage)
    end

    function Session.CloseBoot()
        dismissed = true
        if gui then pcall(function() gui:Destroy() end) end
        gui, label = nil, nil
    end

    function Session.ResetPartial()
        if Session.UnbindInput then pcall(Session.UnbindInput) end
        for _, connection in ipairs(Session.StartupConnections or {}) do
            pcall(function() connection:Disconnect() end)
        end
        for _, screen in ipairs(Session.StartupGuis or {}) do
            pcall(function() screen:Destroy() end)
        end
        if Session.StartupWindow then pcall(function() Session.StartupWindow:Destroy() end) end
    end

    function Session.FailStartup(message)
        Session.Failed = true
        Session.FailedStage, Session.StartupError = Session.Stage, tostring(message)
        Session.ResetPartial()
        local detail = "Gagal pada " .. tostring(Session.FailedStage) .. "\n" .. Session.StartupError
        warn("[Xoercy.net] " .. detail)
        draw(detail .. "\nKirim screenshot pesan ini.")
    end

    Session.Cleanup = function()
        if Session.Closed then return end
        Session.Closed = true
        Session.ResetPartial()
        Session.CloseBoot()
    end
    Session.Report(Session.Stage)
    task.spawn(function()
        while alive() and not Session.Ready do
            task.wait(0.5)
            if not alive() or Session.Ready then break end
            local seconds = math.floor(os.clock() - stageAt)
            if seconds >= 10 then
                draw("Masih memuat (" .. seconds .. " detik)\n" .. Session.Stage)
            end
        end
    end)
end)() end


local startupOk, startupError = xpcall(function()
do
    local getId = getthreadidentity or get_thread_identity or getidentity or (syn and syn.get_thread_identity)
    if type(getId) == "function" then pcall(function() Session.Ident = getId() end) end
    Session.Exec = coroutine.create(function(job)
        while true do
            job.ok, job.err = pcall(job.fn)
            job.done = true
            Session.ExecBusy = false
            job = coroutine.yield()
        end
    end)
end

---------------------------------------------------------------------
-- SERVICES & MODULE GAME
---------------------------------------------------------------------
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
Session.Report("Menunggu PlayerGui")
assert(LocalPlayer, "Masuk ke game Roblox terlebih dahulu")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
assert(PlayerGui, "PlayerGui belum tersedia setelah 15 detik; masuk world lalu execute ulang")

-- Cari dependensi tanpa menunggu satu lokasi folder selamanya.
local Shared = (function()
    local boot = { Modules = {}, Errors = {}, Sources = {}, Missing = {}, Version = "startup r10" }
    local wanted = { itemdb = true, inventory = true, net = true, particles = true,
        worldmenu = true, roles = true, sfx = true, splice = true }
    local seen, containers, remotes, gameGui = {}, {}, nil, nil

    local function note(text)
        Session.Report("Data game: " .. tostring(text))
    end
    local function field(v, k)
        local ok, value = pcall(function() return v[k] end)
        if ok then return value end
    end
    local function path(node)
        local ok, value = pcall(function() return node:GetFullName() end)
        return ok and tostring(value) or tostring(field(node, "Name") or "modul")
    end
    local function inspect(node)
        if seen[node] then return end
        seen[node] = true
        local name = field(node, "Name")
        if type(name) ~= "string" then return end
        local key = string.lower(name)
        if key == "worldremotes" and not remotes then remotes = node end
        if key == "gamegui" and not gameGui then gameGui = node end
        if not wanted[key] then return end
        local ok, isModule = pcall(function() return node:IsA("ModuleScript") end)
        if not (ok and isModule) then return end
        local list = boot.Modules[key]
        if not list then list = {}; boot.Modules[key] = list end
        if #list < 8 then list[#list + 1] = node end
    end

    local old = ReplicatedStorage:FindFirstChild("Shared")
    if old then
        local ok, children = pcall(function() return old:GetChildren() end)
        if ok then for _, node in ipairs(children) do inspect(node) end end
    end
    containers[#containers + 1] = ReplicatedStorage
    containers[#containers + 1] = PlayerGui
    local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
    if scripts then containers[#containers + 1] = scripts end
    local okFirst, first = pcall(game.GetService, game, "ReplicatedFirst")
    if okFirst and first then containers[#containers + 1] = first end
    note("mencari modul yang tersedia")
    for _, root in ipairs(containers) do
        inspect(root)
        local ok, descendants = pcall(function() return root:GetDescendants() end)
        if ok and type(descendants) == "table" then
            for i, node in ipairs(descendants) do
                inspect(node)
                if i % 25 == 0 then Session.Breathe() end
            end
        end
    end
    for _, enumerate in ipairs({ getloadedmodules or false, getnilinstances or false }) do
        if type(enumerate) == "function" then
            local ok, nodes = pcall(enumerate)
            if ok and type(nodes) == "table" then
                for _, node in pairs(nodes) do inspect(node) end
            end
        end
    end

    function boot:FindFirstChild(name)
        local list = self.Modules[string.lower(tostring(name))]
        return list and list[1] or nil
    end
    function boot.catalog(value)
        if type(value) ~= "table" then return false end
        local count, checked = 0, 0
        for id, entry in next, value do
            checked = checked + 1
            if type(id) == "number" and type(entry) == "table"
                and type(rawget(entry, "name")) == "string"
                and (type(rawget(entry, "hits")) == "number" or type(rawget(entry, "solid")) == "boolean"
                    or type(rawget(entry, "grow")) == "number") then
                count = count + 1
                if count >= 3 then return true end
            end
            if checked >= 64 then break end
        end
        return false
    end
    function boot.network(value)
        if type(value) ~= "table" then return false end
        local tile, act = rawget(value, "tile"), rawget(value, "act")
        return type(tile) == "table" and type(field(tile, "send")) == "function"
            and type(act) == "table" and type(field(act, "send")) == "function"
    end
    local function requireBounded(node)
        if not (task and type(task.spawn) == "function" and type(task.wait) == "function") then
            return false, "task.spawn / task.wait tidak tersedia"
        end
        local job = { done = false }
        local thread = task.spawn(function()
            job.ok, job.value = pcall(require, node)
            job.done = true
        end)
        local start = os.clock()
        while not job.done and os.clock() - start < 3 do task.wait() end
        if not job.done then
            if type(task.cancel) == "function" then pcall(task.cancel, thread) end
            return false, "require melewati batas 3 detik"
        end
        return job.ok, job.value
    end
    local function import(name, validate)
        local candidates = boot.Modules[string.lower(name)] or {}
        for _, node in ipairs(candidates) do
            note("memuat " .. name .. " dari " .. path(node))
            local ok, value = requireBounded(node)
            if ok and type(value) == "table" and (not validate or validate(value)) then
                boot.Sources[name] = path(node)
                return true, value
            end
            boot.Errors[#boot.Errors + 1] = name .. " @ " .. path(node) .. ": "
                .. (ok and "format modul tidak cocok" or tostring(value))
        end
        return false, nil
    end
    function boot:Load(name)
        return import(name)
    end

    local itemOK
    itemOK, boot.ItemDB = import("ItemDB", boot.catalog)
    boot.InventoryOK, boot.Inventory = import("Inventory")
    boot.NetOK, boot.Net = import("Net", boot.network)
    boot.ParticlesOK, boot.Particles = import("Particles")
    boot.MenuOK, boot.Menu = import("WorldMenu")
    boot.RolesOK, boot.Roles = import("Roles")
    boot.SfxOK, boot.Sfx = import("Sfx")
    -- Modul dapat dilepas dari tree setelah dimuat. Cek bentuk data yang dipakai
    -- script, tanpa require() semua ModuleScript yang tidak dikenal.
    if (not itemOK or not boot.NetOK) and type(getgc) == "function" then
        note("mencari data item / jaringan yang sudah dimuat game")
        local ok, objects = pcall(getgc, true)
        if ok and type(objects) == "table" then
            local function consider(value, label)
                if type(value) ~= "table" or value == G or value == _G or value == boot then return end
                if not itemOK and boot.catalog(value) then
                    itemOK, boot.ItemDB = true, value
                    boot.Sources.ItemDB = label
                end
                if not boot.NetOK and boot.network(value) then
                    boot.NetOK, boot.Net = true, value
                    boot.Sources.Net = label
                end
            end
            local checked = 0
            for _, value in pairs(objects) do
                consider(value, "data game yang sudah dimuat (getgc)")
                checked = checked + 1
                if itemOK and boot.NetOK then break end
                if checked % 25 == 0 then Session.Breathe() end
            end
            -- Beberapa executor hanya mengekspos fungsi, sementara data modulnya
            -- masih dapat dibaca melalui upvalue fungsi game yang sudah berjalan.
            if not itemOK or not boot.NetOK then
                note("menelusuri data modul yang ditangkap fungsi game")
                local bulk = getupvalues or (debug and debug.getupvalues)
                local single = getupvalue or (debug and debug.getupvalue)
                for _, fn in pairs(objects) do
                    if type(fn) == "function" then
                        local values
                        if type(bulk) == "function" then
                            local okValues, found = pcall(bulk, fn)
                            if okValues and type(found) == "table" then values = found end
                        end
                        if values then
                            for _, value in pairs(values) do consider(value, "upvalue fungsi game") end
                        elseif type(single) == "function" then
                            for i = 1, 40 do
                                local okValue, first, second = pcall(single, fn, i)
                                if not okValue or (first == nil and second == nil) then break end
                                consider(second ~= nil and second or first, "upvalue fungsi game")
                            end
                        end
                    end
                    checked = checked + 1
                    if itemOK and boot.NetOK then break end
                    if checked % 25 == 0 then Session.Breathe() end
                end
            end
        end
    end
    boot.Inventory = boot.Inventory or {}
    boot.GameGui = gameGui or PlayerGui
    boot.Remotes = remotes
    if not remotes then
        boot.EmptyRemotes = Instance.new("Folder")
        boot.EmptyRemotes.Name = "XoercyNoLegacyRemotes"
        boot.Remotes = boot.EmptyRemotes
    end
    for _, entry in ipairs({ {"Inventory", boot.InventoryOK}, {"Net", boot.NetOK},
        {"Particles", boot.ParticlesOK}, {"WorldMenu", boot.MenuOK}, {"Roles", boot.RolesOK}, {"Sfx", boot.SfxOK} }) do
        if not entry[2] then boot.Missing[#boot.Missing + 1] = entry[1] end
    end
    boot.Status = "ItemDB: " .. tostring(boot.Sources.ItemDB or "belum ditemukan")
        .. (#boot.Missing > 0 and (" | modul opsional belum terbaca: " .. table.concat(boot.Missing, ", ")) or "")
    if not itemOK then
        local names = {}
        for name, candidates in pairs(boot.Modules) do
            if #candidates > 0 then names[#names + 1] = name .. " @ " .. path(candidates[1]) end
        end
        table.sort(names)
        local message = "ItemDB belum ditemukan. Script tidak akan menunggu Shared tanpa batas.\n"
            .. "Modul terbaca: " .. (#names > 0 and table.concat(names, "; ") or "tidak ada nama modul lama")
            .. (#boot.Errors > 0 and ("\n" .. table.concat(boot.Errors, "\n")) or "")
        note(message)
        if boot.EmptyRemotes then boot.EmptyRemotes:Destroy() end
        error(message, 0)
    end
    note(boot.Status)
    return boot
end)()
local WorldRemotes = Shared.Remotes
local SetTileRemote = WorldRemotes:FindFirstChild("SetTile")
local ItemDB = Shared.ItemDB
local InventoryModule = Shared.Inventory
local NetOk, Net = Shared.NetOK, Shared.Net
local GameGui = Shared.GameGui
local ParticlesOk, ParticlesModule = Shared.ParticlesOK, Shared.Particles
local MenuModOk, MenuModule = Shared.MenuOK, Shared.Menu
local RolesOk, RolesModule = Shared.RolesOK, Shared.Roles
local SfxOk, SfxModule = Shared.SfxOK, Shared.Sfx

local WindUI = (function()
    local urls = {
        "https://github.com/Footagesus/WindUI/releases/download/1.6.66/main.lua",
        "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
    }
    local failures = {}
    -- Simpan pustaka UI versi tetap (1.6.66) supaya execute berikutnya tidak mengunduh ulang.
    local cacheFile, pinned = "Xoercy_WindUI_1.6.66.lua", urls[1]
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, has = pcall(isfile, cacheFile)
        if ok and has then table.insert(urls, 1, "cache") end
    end
    for i, url in ipairs(urls) do
        Session.Report(("Mengunduh UI (%d/%d)"):format(i, #urls))
        local job = { done = false }
        local thread = task.spawn(function()
            if url == "cache" then
                job.ok, job.body = pcall(readfile, cacheFile)
            else
                job.ok, job.body = pcall(game.HttpGet, game, url)
            end
            job.done = true
        end)
        local at = os.clock()
        while not job.done and alive() and os.clock() - at < 12 do task.wait(0.05) end
        if not alive() then error("Sesi tes sudah diganti / ditutup", 0) end
        if not job.done then
            if type(task.cancel) == "function" then pcall(task.cancel, thread) end
            failures[#failures + 1] = "Jalur " .. i .. ": HTTP melewati 12 detik"
        elseif not job.ok or type(job.body) ~= "string" or #job.body < 1000 then
            failures[#failures + 1] = "Jalur " .. i .. ": " .. tostring(job.body):sub(1, 150)
        else
            Session.Report("Memuat pustaka UI dari jalur " .. i)
            local chunk, compileError = loadstring(job.body, "=XoercyWindUI")
            if chunk then
                -- Fallback parent hanya untuk pustaka UI ini; fungsi gethui
                -- global milik executor tidak diubah.
                if type(getfenv) == "function" and type(setfenv) == "function" then
                    local okEnv, environment = pcall(getfenv, chunk)
                    if okEnv and type(environment) == "table" then
                        local uiEnvironment = setmetatable({
                            gethui = function() return Session.GuiParent(PlayerGui) end,
                        }, { __index = environment, __newindex = environment })
                        pcall(setfenv, chunk, uiEnvironment)
                    end
                end
                local ok, library = pcall(chunk)
                if ok and type(library) == "table" and type(library.CreateWindow) == "function" then
                    if url == pinned and type(writefile) == "function" then pcall(writefile, cacheFile, job.body) end
                    return library
                end
                failures[#failures + 1] = "Jalur " .. i .. ": " .. tostring(library):sub(1, 180)
            else
                failures[#failures + 1] = "Jalur " .. i .. ": " .. tostring(compileError):sub(1, 180)
            end
        end
    end
    error("WindUI gagal dimuat. " .. table.concat(failures, " | "), 0)
end)()

---------------------------------------------------------------------
-- PENGATURAN & DATA
---------------------------------------------------------------------
local State = {
    Running = false,
    Mode = "Place + Break",       -- "Place + Break" | "Break saja" | "Place saja"
    PlaceMs = 250,                -- jeda setelah tiap place
    BreakMs = 220,                -- jeda tiap pukulan (normal 220)
    AfterBreakMs = 300,           -- jeda setelah block hancur
    HitsOverride = 0,             -- jumlah pukulan manual (0 = otomatis)
    BreakBackground = true,       -- selalu ikut pecah background (tanpa tombol)
    MultiTarget = 1,              -- jumlah tile dipukul bergantian (1 = biasa)
    SelectedId = nil,
    Offsets = {},                 -- tile yang dipilih di Grid
    CalibX = 0,
    CalibY = 0,
    AntiAfk = true,
    MutePunch = true,
    Visual = true,                -- animasi tangan saat break / place / tanam / panen (tampilan saja)
    LiteMode = false,
    AutoCollect = true,           -- ambil drop di tile yang dipilih
    CollectAround = false,        -- ambil drop di sekitar karakter (radius) kapan saja
    CollectRadius = 3,            -- jari-jari collect (tile), dipakai mode Remote
    CollectMode = "Sentuhan",     -- "Sentuhan" (badan, seperti main manual) / "Remote" (ambil dari jauh, cara lama)
    Override = nil,               -- Pabrik memakai tile & block sendiri
    Quiet = false,                -- tanpa notifikasi (dipakai Pabrik)
    Cycles = 0,
    Placed = 0,
    Broken = 0,
    Collected = 0,                -- jumlah drop yang diambil
    CollectFail = 0,              -- jumlah drop yang ditolak server
    LastAction = "-",
    SeedDrop = false,             -- seed hasil break sudah banyak -> drop ke titik drop
    SeedDropAt = 190,             -- drop kalau seed sudah sebanyak ini
    SeedKeep = 0,                 -- seed yang disisakan
    BlockDrop = false,            -- drop block yang dipilih ke titik drop
    BlockDropAt = 190,            -- drop block kalau sudah sebanyak ini (0 = mati)
    BlockKeep = 0,                -- block yang disisakan
    BlockPoint = {},              -- [blockId] = { x, y, world } koordinat khusus block
    Dropped = 0,
    DropPause = false,            -- Auto Farm dijeda sementara (sedang pergi drop)
}

local Misc = {
    Speed = 100,      -- walkspeed % (100 = normal)
    InfJump = false,
    Ghost = false,    -- fly + tembus block
    UpHeld = false,   -- tombol ▲ di layar ditahan
    DownHeld = false, -- tombol ▼ di layar ditahan
    CustomName = true,          -- watermark nama (selalu aktif, mati hanya saat script ditutup)
    NameText = "Xoercy.net",  -- teks watermark
}

-- Auto Clear World
local Clear = {
    Running = false,
    IncludeBg = true,         -- ikut pecah background
    UseBlock = true,          -- taruh block kalau tidak ada pijakan
    ScaffoldId = nil,         -- block yang dipakai untuk pijakan
    Collect = true,           -- ambil drop tiap habis pecah
    Sweep = "Kiri → Kanan",   -- "Kiri → Kanan" atau "Zig-zag"
    Skip = {},                -- tile yang dilewati sementara
    TopRow = -1,              -- baris yang sedang dibersihkan
    DirRow = nil,             -- arah zig-zag untuk baris ini
    Dir = nil,
    Broken = 0,
    Remaining = -1,
    Status = "-",
}

-- Auto Splice: tanam Seed A lalu splice Seed B
local Splice = {
    Running = false,
    Roam = true,        -- keliling world pakai A* (false = hanya tile Grid)
    Roaming = false,
    A = nil,
    B = nil,
    Ms = 300,
    Made = 0,
    Planted = 0,
    Fail = {},
    Skip = {},
    Status = "-",
    Row = {},           -- baris yang sedang dikerjakan (rapi per baris)
}

-- Lahan (farm world): baris block dari atas ke bawah
local Land = {
    X0 = 0, X1 = 99,  -- kolom awal & akhir
    Y0 = 2,           -- baris block paling atas
    Gap = 2,          -- jarak antar baris (2 = ada 1 tile kosong untuk pohon)
    Rows = 10,        -- jumlah baris
    Stairs = true,    -- ujung baris dibuka bergantian kiri/kanan (jalan naik-turun seperti tangga)
    Picture = true,   -- bentuk sesuai gambar: selebar world, ujung kiri & kanan kosong
    Margin = 2,       -- jumlah kolom kosong di tiap ujung
}

-- Bangun Lahan
local Build = {
    Running = false,
    BlockId = nil,
    UseBlock = true,     -- boleh taruh block pijakan kalau baris pertama tidak terjangkau
    PLATFORM_ID = 102,   -- Wooden Platform: tembus dari bawah, dipijak dari atas
    PutId = nil,         -- item Auto Put
    PutPoint = {},       -- titik ambil stok { x, y, world }
    Putting = false,
    Produce = true,      -- block kurang -> produksi dulu (tanam & panen) sampai cukup
    ThenPabrik = false,  -- selesai -> langsung jalankan Pabrik
    Placed = 0,
    Phase = "-",
    Status = "-",
    Skip = {},
    FieldSkip = {},      -- tile panen / tanam yang dilewati sementara (produksi block)
    Row = {},            -- baris tanam produksi yang sedang dikerjakan
    Harvested = 0,
    Planted = 0,
    Dug = 0,             -- tile yang digali (block + background)
    Carved = {},         -- [idx] = true: block-nya digali Bangun Lahan (background ikut dipecah)
    Surface = nil,       -- y permukaan tanah asli (di bawahnya background ikut dipecah)
    Under = {},          -- [baris] = waktu: sementara pasang dari bawah (tidak bisa naik ke baris itu)
    BreakTimes = {},     -- tile yang terus balik lagi setelah digali
    LavaSkip = {},       -- jeda singkat hanya jika pukulan lava gagal
    LavaCleared = 0,
    FindSeed = true,     -- tidak ada seed & pohon: sisakan block untuk cari seed
    LevelSkip = {},
    Marks = {},          -- [baris] = sudah ditanami
    PunchMs = 200,       -- jeda tangan Dirt Farm; tidak mengubah Auto Farm / Pabrik
    Reserve = 0,         -- block yang tidak boleh dipasang (disisakan untuk bikin seed)
    RESERVE = 10,        -- sisakan block segini saat produksi
    BreakX = -1, BreakY = -1, -- posisi break produksi (belum diatur = otomatis di ujung kanan baris)
    Tiles = {},          -- tile break produksi, relatif ke posisi break ("dx,dy") (Grid mode Lahan)
}

-- Vending: isi stock dari drop / kosongkan sampai habis
local Vend = {
    Running = false,
    Mode = "Isi stock dari drop",  -- atau "Kosongkan sampai habis"
    Point = "",                    -- titik drop vending: "WORLD" / "WORLD:ID" (kosong = world ini)
    Status = "-",
    Stocked = 0, Taken = 0, Dropped = 0,
    Picked = {},                   -- [id] = jumlah hasil pungut yang belum masuk vending
    Items = {},                    -- item yang boleh diambil / di-stock / dikosongkan (kosong = semua)
    Kind = "Semua",                -- "Semua" / "Block saja" / "Seed saja"
    Seen = {},                     -- item yang pernah terlihat (vending, tas, drop) untuk daftar pilihan
    DropX = -1, DropY = -1,        -- posisi berdiri di titik drop vending (-1 = titik kedatangan)
    Carry = {},                    -- [id] = jumlah yang diambil dari vending (mode kosongkan)
}

-- Pabrik: break block -> tanam seed -> panen -> break lagi, seed lebihan di-drop
local Pabrik = {
    Running = false,
    SeedId = nil,
    BlockId = nil,
    WholeWorld = false,  -- tanam & panen di seluruh world (bukan hanya lahan)
    Tiles = {},          -- tile break, relatif ke posisi break ("dx,dy")
    BreakX = -1, BreakY = -1,
    BreakSec = 60,       -- lama 1 sesi break sebelum cek pohon lagi
    Drop = true,
    Keep = 50,           -- seed yang disisakan untuk ditanam lagi
    DropAt = 200,        -- drop kalau seed sudah sebanyak ini
    DropWorld = "",      -- "" = world ini | "WORLD" | "WORLD:ID"
    DropX = -1, DropY = -1,
    Harvested = 0,
    Planted = 0,
    Dropped = 0,
    Skip = {},
    Status = "-",
    Traveling = false,
    Home = "",
    Zone = nil,          -- tempat drop (tidak ikut di-collect), dipakai semua fitur drop
    Row = {},            -- baris tanam yang sedang dikerjakan
}

local Guard = {
    On = false,
    Who = "Staff (Mod/Dev)",   -- "Staff (Mod/Dev)" | "Semua pemain"
    StopAll = true,            -- diam semua aktivitas
    Leave = false,             -- keluar world
    AutoBack = true,           -- lanjut lagi setelah aman
    BackSec = 60,              -- (keluar world) tunggu sebelum masuk lagi
    CalmSec = 5,               -- (diam) tunggu sepi dulu sebelum lanjut
    Mode = "idle",             -- idle | pause | away | out | back
    Allow = {},                -- pemain biasa yang sudah ada saat Penjaga dinyalakan (diabaikan)
    Alerted = {},              -- sudah diberi peringatan
    Saved = nil,               -- aktivitas sebelum dihentikan
    Token = 0,
    BackAt = 0,
    CalmAt = nil,
    LeftFg = nil,
    BackText = nil,
    Status = "Mati",
    Detected = 0,
}

-- Farmer: panen & tanam otomatis
local Farmer = {
    Running = false,
    Harvest = true,
    HarvestOnly = true, -- fokus panen sampai Auto Plant diaktifkan sendiri
    Plant = false,
    Collect = true,
    UseBlock = false,   -- taruh block kalau tidak ada jalan
    ScaffoldId = nil,
    HarvestMs = 250,    -- jeda setelah tiap panen
    PlantMs = 250,      -- jeda setelah tiap tanam
    SeedId = nil,
    Skip = {},
    Harvested = 0,
    Planted = 0,
    Status = "-",
    Drop = false,       -- Farmer menyimpan hasil; tidak memakai auto drop
    DropAt = 190,       -- drop kalau item hasil panen sudah sebanyak ini
    Keep = 50,          -- seed tanam yang disisakan
    Dropped = 0,
    Got = {},           -- seed pohon yang pernah dipanen (untuk cari item hasil panen)
    Row = {},           -- baris tanam yang sedang dikerjakan (tanam rapi per baris)
}

-- Tombol gerak buatan (dipakai Clear & Farmer)
local AutoInput = { active = false, left = false, right = false, jump = false, down = false }

-- Auto Chat
local Spam = {
    On = false,
    Texts = {},         -- daftar pesan, dikirim bergantian
    IntervalSec = 6,
    Index = 1,
    Sent = 0,
    Last = "-",
}

local Refs = {
    World = nil,      -- data world (fg, bg, ukuran)
    Inv = nil,        -- inventori
    SetTile = nil,    -- fungsi place game
    State = nil,      -- posisi karakter
    Punch = nil,      -- fungsi pukul game
    Particles = {},   -- particle (untuk mode Lite)
    Menu = nil,       -- menu game (keluar / masuk world)
    Gems = nil,       -- update angka gems
    Hud = nil,        -- jangkauan pukul & place
    Trees = nil,      -- data pohon (waktu tanam)
    Others = nil,     -- daftar pemain lain di world (untuk Penjaga)
}

-- Daftar drop di world (diambil dari game)
local Drops = { list = nil, update = nil, brokeAt = {} }
-- Animasi aksi: fungsi gambar tangan game + nomor upvalue "aksi terakhir" (diisi saat hubungkan)
local Anim = { fn = nil, idx = nil, set = nil }
local DropFailUntil = {}   -- drop yang ditolak, dicoba lagi nanti

local UI = { Tabs = {} }

-- Status tersembunyi tidak perlu menghitung isi world atau membangun ulang menu.
function UI.menuOpen()
    local window = UI.Window
    return alive() and window ~= nil and window.Closed ~= true and window.Destroyed ~= true
end

function UI.visible(tabName)
    if not UI.menuOpen() then return false end
    local tab = UI.Tabs[tabName]
    if not tab then return false end
    -- WindUI lama yang tidak mengekspos Selected tetap bisa memperbarui status.
    return tab.Selected ~= false
end

-- Jalankan fn dengan izin penuh. Hasil: ok, err (seperti pcall)
function UI.ident()
    local getId = getthreadidentity or get_thread_identity or getidentity or (syn and syn.get_thread_identity)
    if type(getId) ~= "function" then return nil end
    local ok, v = pcall(getId)
    return ok and v or nil
end
function UI.exec(fn)
    local setId = setthreadidentity or set_thread_identity or setidentity or (syn and syn.set_thread_identity)
    local function elevate()
        if Session.Ident and type(setId) == "function" then pcall(setId, Session.Ident) end
    end
    local co = Session.Exec
    if co and not Session.ExecBusy and coroutine.status(co) == "suspended" then
        local job = { fn = function() elevate(); fn() end }
        Session.ExecBusy = true
        local okR, errR = coroutine.resume(co, job)
        if okR then
            -- Refresh bisa yield. Tunggu hasil sebenarnya, bukan hasil resume pertama.
            local deadline = os.clock() + 10
            while not job.done do
                if not alive() then return false, "Sesi script sudah ditutup" end
                if os.clock() >= deadline then return false, "Pekerjaan UI belum selesai setelah 10 detik" end
                task.wait()
            end
            return job.ok, job.err
        end
        Session.ExecBusy = false
        return false, tostring(errR)
    end
    -- cadangan: jalankan di thread ini (setelah identitasnya dikembalikan)
    elevate()
    local ok2, err2 = pcall(fn)
    if ok2 then return true end
    return false, tostring(err2)
end
UI.Jobs = {}
function UI.later(key, fn, delay)
    if not alive() then return end
    UI.Jobs[key] = { fn = fn, at = os.clock() + (delay or 0) }
end
-- Jalankan pekerjaan UI yang sudah waktunya (dipanggil oleh thread INIT, lihat bagian INIT)
function UI.runJobs()
    if not alive() then return end
    local now = os.clock()
    local due = {}
    for key, job in pairs(UI.Jobs) do
        if now >= job.at then due[#due + 1] = key end
    end
    for _, key in ipairs(due) do
        if not alive() then break end
        local job = UI.Jobs[key]
        if job and now >= job.at then
            UI.Jobs[key] = nil
            local ok, err = pcall(job.fn)
            if not ok then warn("[Xoercy.net] UI job " .. tostring(key) .. ": " .. tostring(err)) end
        end
    end
end
local Connections = {}
Session.StartupConnections = Connections
local HitCount = {}   -- hitung pukulan (cadangan)
local PlacedAt = {}   -- kapan tile di-place

---------------------------------------------------------------------
-- BAHASA (Indonesia / English)
---------------------------------------------------------------------
-- Cara kerja:
--   - Semua teks script ditulis dalam Bahasa Indonesia.
--   - Kalau English dipilih, I18N.T(teks) menerjemahkan:
--       1. teks utuh (judul & deskripsi menu) dari daftar EN
--       2. teks yang berubah-ubah (status, notifikasi) per frasa dari daftar PH
--   - Menu WindUI dibungkus (I18N.wrap) supaya judul, deskripsi & isi status ikut diterjemahkan.
local I18N = { Lang = "id", Saved = "id", Ask = true }

do (function() -- fungsi sendiri: variabel di dalam tidak ikut batas 200 local

I18N.EN = {
    -- grup sidebar & tab
    ["Fitur"] = "Features", ["Keamanan"] = "Security", ["Setelan"] = "Setup",
    ["Pengaturan"] = "Settings", ["Penjaga"] = "Guard", ["Statistik"] = "Stats", ["Tas"] = "Bag",
    ["Dirt Farm"] = "Dirt Farm", ["Pabrik"] = "Factory", ["Koneksi"] = "Connection",
    -- kotak
    ["Kontrol"] = "Controls", ["Mode & Kecepatan"] = "Mode & Speed", ["Kecepatan"] = "Speed",
    ["Karakter"] = "Character", ["Opsi"] = "Options", ["Pesan"] = "Messages",
    ["Aksi saat terdeteksi"] = "Action when detected", ["Waktu"] = "Timing", ["Lainnya"] = "Other",
    ["Quest Harian"] = "Daily Quests", ["Pohon (siap panen)"] = "Trees (ready to harvest)",
    ["Auto Recycle (buang item)"] = "Auto Recycle (trash items)", ["Bentuk Dirt Farm"] = "Dirt Farm shape",
    ["Pilihan"] = "Options", ["Posisi & tile break"] = "Break position & tiles",
    ["Koreksi posisi"] = "Position correction", ["Yang dikirim"] = "What to send",
    -- Farm
    ["Bisa juga lewat tombol START di Grid"] = "Can also use the START button in the Grid",
    ["Ambil drop di tile yang dipilih"] = "Pick up drops on the selected tiles",
    ["Collect di sekitar karakter"] = "Collect around character",
    ["Ambil semua drop dalam radius, kapan saja"] = "Pick up all drops within the radius, anytime",
    ["Radius collect (tile)"] = "Collect radius (tiles)",
    ["Dipakai juga Clear, Farmer, Splice & Pabrik. Terlalu jauh bisa ditolak server"] =
        "Also used by Clear, Farmer, Splice & Factory. Too far may be rejected by the server",
    ["Buka Grid Tile"] = "Open Tile Grid",
    ["Kotak 5x5, tengah = karakter"] = "5x5 grid, center = character",
    -- Clear
    ["Status Clear"] = "Clear Status",
    ["Bersihkan dari baris atas ke bawah"] = "Clear from the top row down",
    ["Arah sapu"] = "Sweep direction",
    ["Zig-zag lebih cepat (tidak balik ke kiri)"] = "Zig-zag is faster (no going back left)",
    ["Pakai block pijakan"] = "Use scaffold blocks",
    ["Taruh block untuk lewat jurang / naik ke block melayang"] = "Place blocks to cross gaps / reach floating blocks",
    ["Block pijakan"] = "Scaffold block",
    ["Block yang dipakai untuk pijakan"] = "Block used as scaffold",
    ["Auto collect tiap habis pecah"] = "Auto collect after each break",
    ["Ambil drop di sekitar karakter"] = "Pick up drops around the character",
    ["Reset tile yang dilewati"] = "Reset skipped tiles",
    ["Coba lagi tile yang tadi gagal"] = "Retry tiles that failed",
    -- Farmer
    ["Status Farmer"] = "Farmer Status",
    ["Jalankan Farmer"] = "Run Farmer",
    ["Panen pohon siap & tanam seed otomatis"] = "Harvest ready trees & plant seeds automatically",
    ["Seed untuk ditanam"] = "Seed to plant",
    ["Hanya seed yang ada di inventori"] = "Only seeds in your inventory",
    ["Refresh daftar seed"] = "Refresh seed list",
    ["Hanya pohon yang sudah siap"] = "Only trees that are ready",
    ["Tanam di atas block yang kosong"] = "Plant on top of empty blocks",
    ["Ambil hasil panen di sekitar karakter"] = "Pick up harvest drops around the character",
    ["Jeda setelah tiap panen"] = "Delay after each harvest",
    ["Jeda setelah tiap tanam seed"] = "Delay after each seed planted",
    ["Taruh block kalau tidak ada jalan (block tetap tertinggal)"] = "Place blocks when there is no path (blocks stay behind)",
    -- Speed & opsi
    ["Place semua tile dulu, lalu break"] = "Place all tiles first, then break",
    ["Jeda setelah tiap place"] = "Delay after each place",
    ["Jeda tiap pukulan (normal 220). Dipakai juga Clear"] = "Delay per hit (normal 220). Also used by Clear",
    ["Auto Farm: tile dipukul bergantian (seperti 2 jari). Pakai Rayman's Fist = 2-3 tile segaris sekali pukul"] =
        "Auto Farm: tiles are hit in turns (like 2 fingers). With Rayman's Fist = 2-3 tiles in a line per punch",
    ["Jeda setelah hancur (ms)"] = "Delay after break (ms)",
    ["Tunggu sebelum lanjut ke tile berikutnya"] = "Wait before moving to the next tile",
    ["Mode Lite"] = "Lite Mode",
    ["Matikan particle & suara (HP low-end)"] = "Turn off particles & sounds (low-end phones)",
    ["Mute suara pukulan"] = "Mute punch sounds",
    ["Pukulan per block (cadangan)"] = "Hits per block (fallback)",
    ["Dipakai kalau 'Pukul: TIDAK'. 0 = otomatis"] = "Used when 'Punch: NO'. 0 = automatic",
    ["Pilih Block"] = "Select Block",
    ["Hanya item yang bisa di-place"] = "Only placeable items",
    ["Refresh daftar"] = "Refresh list",
    ["Lompat di udara (bisa kena rollback)"] = "Jump mid-air (may get rolled back)",
    ["Fly + Tembus Block"] = "Fly + Noclip",
    ["Tembus block, pakai tombol ▲/▼ (bisa kena rollback)"] = "Pass through blocks, use the ▲/▼ buttons (may get rolled back)",
    ["Bahasa / Language"] = "Language / Bahasa",
    ["Titik Drop"] = "Drop Point", ["Atur titik drop"] = "Set drop point", ["Drop otomatis"] = "Auto drop",
    ["Seed sudah banyak: jeda, drop ke titik drop (tab Titik Drop), balik ke posisi farm"] =
        "Too many seeds: pause, drop at the drop point (Drop Point tab), return to farm position",
    ["Seed dari block yang dipilih"] = "Seeds of the selected block",
    ["Drop kalau hampir penuh"] = "Drop when almost full",
    ["Hasil panen (block & seed) dibawa ke titik drop (tab Titik Drop)"] =
        "Harvest items (blocks & seeds) are taken to the drop point (Drop Point tab)",
    ["Drop kalau item sudah"] = "Drop when an item reaches",
    ["Maksimal 200 per item"] = "Max 200 per item",
    ["Sisakan seed tanam"] = "Seeds to keep for planting",
    ["Seed yang dipilih untuk ditanam tidak di-drop semua"] = "The planting seed is not dropped completely",
    ["Ke titik drop (tab Titik Drop)"] = "To the drop point (Drop Point tab)",
    ["Block kurang diproduksi dulu, lalu dipasang dari atas seperti ular (tanpa pijakan)"] =
        "Missing blocks are produced first, then placed from the top like a snake (no scaffolding)",
    ["Gali dulu dari permukaan sampai bawah, lalu pasang baris naik sampai atas (baris jadi jembatan). Block habis: produksi 1 baris"] =
        "Digs from the surface down to the bottom first, then places rows upward to the top (each row is its own bridge). Out of blocks: produces on 1 row",
    ["Baris block paling atas. Baris di bawahnya otomatis sampai di atas bedrock (tanah digali)"] =
        "Top block row. Rows below go automatically down to just above bedrock (dirt is dug out)",
    ["Berdiri di atas block pertama baris paling atas, lalu tekan (tangga kiri di sebelah kirinya)"] =
        "Stand on the first block of the top row, then press (left stairs go to its left)",
    ["Baris block paling atas. Baris di bawahnya dibuat otomatis sampai tanah"] =
        "Top block row. Rows below are made automatically down to the ground",
    ["Ganti bahasa, lalu execute ulang"] = "Change language, then re-execute",
    ["Mode collect"] = "Collect mode", ["Sentuhan"] = "Touch",
    ["Berlaku untuk semua fitur. Sentuhan = seperti main manual. Remote = ambil dari jauh (cara lama, cepat)"] =
        "Applies to all features. Touch = like manual play. Remote = picks up from a distance (old method, fast)",
    ["Ambil drop di semua tile grid (caranya ikut Mode collect)"] = "Pick up drops on all grid tiles (method follows Collect mode)",
    ["Radius collect (mode Remote)"] = "Collect radius (Remote mode)",
    ["Jarak ambil drop di sekitar karakter (tile)"] = "Pickup distance around the character (tiles)",
    ["Animasi aksi"] = "Action animation",
    ["Tangan bergerak saat break / place / tanam / panen + efek place. Matikan untuk hemat FPS"] =
        "Arm moves on break / place / plant / harvest + place effect. Turn off to save FPS",
    ["Jenis item"] = "Item type",
    ["Berlaku untuk isi stock (drop yang dipungut) dan kosongkan (vending yang diambil)"] =
        "Applies to stock (drops picked up) and empty (vendings taken from)",
    ["Block saja"] = "Blocks only", ["Seed saja"] = "Seeds only",
    ["Item yang diambil"] = "Items to take",
    ["Bisa pilih banyak. Kosong = semua item. Daftar: isi vending, tas & drop yang terlihat"] =
        "Multi-select. Empty = all items. List: vending contents, backpack & seen drops",
    ["Muat ulang daftar item"] = "Reload item list",
    ["Pilih item"] = "Pick items",
    ["Tambah item yang dipegang"] = "Add the held item",
    ["Pilih item di tas game (dipegang), lalu tekan. Masuk ke daftar item yang diambil"] =
        "Select an item in the game backpack (held), then press. Adds it to the items to take",
    ["Hapus pilihan item"] = "Clear item selection",
    ["Kembali ke semua item"] = "Back to all items",
    ["Simpan posisi drop vending (posisi karakter)"] = "Save vending drop position (character position)",
    ["Berdiri di tempat drop (boleh di world titik drop), lalu tekan. Dipakai mode isi stock & kosongkan"] =
        "Stand at the drop spot (can be in the drop-point world), then press. Used by stock & empty modes",
    ["Hapus posisi drop vending"] = "Clear vending drop position",
    ["Drop / tunggu di titik kedatangan (pintu) saja"] = "Drop / wait at the arrival point (door) only",
    ["Ambil item dari vending, tas & drop di world ini"] = "Read items from vendings, backpack & drops in this world",
    ["Posisi break produksi = posisi karakter"] = "Production break position = character position",
    ["Berdiri di tempat break lalu tekan. Tekan lagi di tempat yang sama = kembali otomatis"] =
        "Stand at the break spot and press. Press again at the same spot = back to automatic",
    ["Pilih tile break produksi (Grid)"] = "Pick production break tiles (Grid)",
    ["Grid terbuka dalam mode Dirt Farm (terpisah dari Auto Farm & Pabrik)"] =
        "Grid opens in Dirt Farm mode (separate from Auto Farm & Factory)",
    ["Status Vending"] = "Vending Status",
    ["Jalankan Vending"] = "Run Vending",
    ["Jalankan di world vending milikmu"] = "Run it in your vending world",
    ["Titik drop vending"] = "Vending drop point",
    ["WORLD atau WORLD:ID (kosong = world ini). Isi stock: ambil drop di sini. Kosongkan: drop di sini"] =
        "WORLD or WORLD:ID (empty = this world). Stock: picks up drops here. Empty: drops here",
    ["Isi stock dari drop"] = "Stock from drops",
    ["Kosongkan sampai habis"] = "Empty until done",
    ["Drop di semua tile grid diambil dengan sentuhan badan (melangkah / lompat), tanpa remote"] =
        "Drops on every grid tile are picked up by body touch (step / jump), no remote",
    ["Drop di sekitar disusuri sampai tersentuh badan (tanpa remote)"] =
        "Nearby drops are walked over until the body touches them (no remote)",
    -- Chat
    ["Status Chat"] = "Chat Status",
    ["Daftar pesan"] = "Message list",
    ["Pisahkan dengan |   contoh: halo|jual dirt"] = "Separate with |   example: hi|selling dirt",
    ["pesan 1|pesan 2|pesan 3"] = "message 1|message 2|message 3",
    ["Interval (detik)"] = "Interval (seconds)",
    ["Jeda antar pesan (min 3 detik)"] = "Delay between messages (min 3 seconds)",
    ["Kirim pesan bergantian sesuai urutan"] = "Send messages in order, one after another",
    ["Kirim 1 pesan sekarang"] = "Send 1 message now",
    ["Tes kirim pesan berikutnya"] = "Test sending the next message",
    ["Isi daftar pesan dulu (tekan Enter setelah mengetik)"] = "Fill in the message list first (press Enter after typing)",
    -- Penjaga
    ["Status Penjaga"] = "Guard Status",
    ["Mati"] = "Off",
    ["Aktifkan Penjaga"] = "Enable Guard",
    ["Pantau Mod / Dev / pemain yang masuk world"] = "Watch for Mods / Devs / players entering the world",
    ["Yang dideteksi"] = "Detect",
    ["Semua pemain: yang sudah ada saat dinyalakan diabaikan"] = "All players: those already here when enabled are ignored",
    ["Diam semua aktivitas"] = "Pause all activities",
    ["Keluar world"] = "Leave world",
    ["Langsung keluar world saat terdeteksi"] = "Leave the world immediately when detected",
    ["Lanjut otomatis setelah aman"] = "Auto resume when safe",
    ["Keluar world: masuk lagi, cek, lalu lanjut aktivitas sebelumnya"] = "Leave world: rejoin, check, then resume previous activity",
    ["Masuk world lagi setelah (detik)"] = "Rejoin world after (seconds)",
    ["Untuk mode keluar world"] = "For leave-world mode",
    ["Tunggu aman (detik)"] = "Safe wait (seconds)",
    ["Untuk mode diam: jeda setelah mereka pergi"] = "For pause mode: delay after they leave",
    ["Abaikan pemain yang ada sekarang"] = "Ignore players here now",
    ["Untuk teman / akun sendiri (staff tetap dideteksi)"] = "For friends / alt accounts (staff are still detected)",
    ["Batalkan tunggu / lanjut"] = "Cancel wait / resume",
    ["Hentikan proses keluar-masuk & lanjut otomatis"] = "Stop the leave-rejoin process & auto resume",
    ["Dibatalkan"] = "Cancelled",
    -- Bonus
    ["Klaim hadiah quest yang sudah selesai"] = "Claim rewards for finished quests",
    ["Cek quest sekarang"] = "Check quests now",
    ["Tukar semua code aktif yang belum dipakai"] = "Redeem all active codes not used yet",
    ["Cek code sekarang"] = "Check codes now",
    ["Redeem code manual"] = "Redeem code manually",
    ["Ketik code lalu tekan Enter"] = "Type a code then press Enter",
    ["KODE"] = "CODE",
    -- Growscan
    ["Info World"] = "World Info",
    ["Tekan Scan sekarang"] = "Press Scan now",
    ["Update otomatis tiap 2 detik"] = "Auto update every 2 seconds",
    ["Scan sekarang"] = "Scan now",
    ["Cari item"] = "Search item",
    ["Saring nama item (kosongkan = semua)"] = "Filter item name (empty = all)",
    ["contoh: seed"] = "example: seed",
    ["Daftar"] = "List",
    -- Statistik
    ["Sesi ini"] = "This session",
    ["Reset statistik"] = "Reset stats",
    ["Mulai hitung dari nol"] = "Start counting from zero",
    ["Kirim ke Discord sekarang"] = "Send to Discord now",
    ["Perlu webhook di tab Discord"] = "Needs a webhook in the Discord tab",
    ["Aktifkan webhook Discord dulu"] = "Enable the Discord webhook first",
    ["Direset"] = "Reset",
    ["Masuk antrian kirim"] = "Added to send queue",
    -- Tas
    ["Item yang dipilih di-recycle otomatis"] = "Selected items are recycled automatically",
    ["Item yang di-recycle"] = "Items to recycle",
    ["Bisa pilih banyak. Tool & lock tidak ditampilkan"] = "Multiple allowed. Tools & locks are not shown",
    ["Recycle kalau jumlah >="] = "Recycle when amount >=",
    ["200 = hanya saat penuh 1 slot"] = "200 = only when a slot is full",
    ["Sisakan"] = "Keep",
    ["Jumlah yang tidak ikut di-recycle"] = "Amount not recycled",
    ["Refresh daftar item"] = "Refresh item list",
    ["100 WL -> 1 DL, 100 DL -> 1 BGL (sama seperti game)"] = "100 WL -> 1 DL, 100 DL -> 1 BGL (same as the game)",
    -- Splice
    ["Status Splice"] = "Splice Status",
    ["Tanam Seed A lalu splice Seed B"] = "Plant Seed A then splice Seed B",
    ["Seed A (ditanam)"] = "Seed A (planted)",
    ["Seed B (di-splice)"] = "Seed B (spliced)",
    ["Keliling world (A*)"] = "Roam world (A*)",
    ["Nyala: jalan ke seluruh world. Mati: hanya tile Grid 5x5"] = "On: walk the whole world. Off: only the 5x5 Grid tiles",
    ["Jeda tanam / splice (ms)"] = "Plant / splice delay (ms)",
    -- Lahan
    ["Status Dirt Farm"] = "Dirt Farm Status",
    ["Bangun Dirt Farm"] = "Build Dirt Farm",
    ["Hitung block, produksi kalau kurang, lalu pasang dari baris bawah"] = "Count blocks, produce if short, then place from the bottom row",
    ["Block Dirt Farm"] = "Dirt Farm block",
    ["Block padat dari inventori"] = "Solid block from inventory",
    ["X awal"] = "Start X",
    ["Kolom paling kiri"] = "Leftmost column",
    ["X akhir"] = "End X",
    ["Kolom paling kanan (lebih dari lebar world = sampai ujung)"] = "Rightmost column (beyond world width = to the edge)",
    ["Y baris atas"] = "Top row Y",
    ["Baris block paling atas (minimal 1)"] = "Topmost block row (minimum 1)",
    ["Jarak antar baris"] = "Row spacing",
    ["2 = y1, y3, y5.. | 3 = y1, y4, y7.. (maks 3 supaya bisa lompat naik)"] = "2 = y1, y3, y5.. | 3 = y1, y4, y7.. (max 3 so you can jump up)",
    ["Jumlah baris"] = "Number of rows",
    ["Tangga di pojok kiri-kanan"] = "Stairs at left-right corners",
    ["Ujung baris dibuka bergantian, jadi bisa turun-naik zig-zag"] = "Row ends open alternately, so you can go up/down in a zig-zag",
    ["Pakai posisi karakter sebagai pojok kiri-atas"] = "Use character position as top-left corner",
    ["X awal = kolom karakter, Y baris atas = tile di bawah kaki"] = "Start X = character column, top row Y = tile under the feet",
    ["Produksi block kalau kurang"] = "Produce blocks if short",
    ["Tanam & panen seed block itu dulu sampai cukup"] = "Plant & harvest that block's seed first until enough",
    ["Boleh taruh block pijakan"] = "Allow scaffold blocks",
    ["Kalau baris paling bawah tidak terjangkau dari tanah"] = "If the bottom row can't be reached from the ground",
    ["Lanjut Pabrik setelah selesai"] = "Start Factory when finished",
    -- Pabrik
    ["Status Pabrik"] = "Factory Status",
    ["Jalankan Pabrik"] = "Run Factory",
    ["Break -> tanam -> panen -> break lagi, seed lebihan di-drop"] = "Break -> plant -> harvest -> break again, extra seeds are dropped",
    ["Seed pabrik"] = "Factory seed",
    ["Block-nya otomatis (contoh: Dirt Seed -> Dirt)"] = "Block is automatic (example: Dirt Seed -> Dirt)",
    ["Tanam di seluruh world"] = "Plant in the whole world",
    ["Mati = hanya di Dirt Farm (tab Dirt Farm)"] = "Off = only on the Dirt Farm (Dirt Farm tab)",
    ["Pakai posisi sekarang untuk break"] = "Use current position for breaking",
    ["Berdiri di tempat break, lalu tekan"] = "Stand at the break spot, then press",
    ["Pilih tile break (Grid)"] = "Select break tiles (Grid)",
    ["Grid terbuka dalam mode Pabrik (terpisah dari tile Auto Farm)"] = "Grid opens in Factory mode (separate from Auto Farm tiles)",
    ["Lama 1 sesi break (detik)"] = "Break session length (seconds)",
    ["Setelah ini cek pohon siap dulu"] = "After this, check for ready trees first",
    ["Sisakan seed"] = "Seeds to keep",
    ["Untuk ditanam lagi"] = "For replanting",
    ["Drop kalau seed sudah"] = "Drop when seeds reach",
    ["Contoh 200 & sisakan 50 = drop 150"] = "Example 200 & keep 50 = drop 150",
    ["World drop"] = "Drop world",
    ["Kosong = world ini | WORLD | WORLD:ID (masuk lewat pintu ID)"] = "Empty = this world | WORLD | WORLD:ID (enter via door ID)",
    ["Pakai posisi sekarang untuk drop"] = "Use current position for dropping",
    ["Berdiri di tempat drop (boleh di world lain), lalu tekan"] = "Stand at the drop spot (can be another world), then press",
    ["Hapus posisi drop"] = "Clear drop position",
    ["Drop di titik kedatangan (pintu) saja"] = "Drop at the arrival point (door) instead",
    ["Ada block tapi posisi / tile break belum diatur"] = "Has blocks but break position / tiles are not set",
    ["Gagal jalan ke posisi break, dicoba lagi nanti"] = "Failed to walk to break position, retrying later",
    -- Koneksi & config
    ["Referensi game"] = "Game references",
    ["Hubungkan ke game"] = "Connect to game",
    ["Pakai setelah pindah world"] = "Use after changing worlds",
    ["Simpan pengaturan otomatis, dimuat lagi saat execute"] = "Save settings automatically, loaded again on execute",
    ["Simpan config sekarang"] = "Save config now",
    ["Hapus file config, lalu execute ulang"] = "Delete the config file, then re-execute",
    ["Koreksi posisi X"] = "Position correction X",
    ["Isi 1 / -1 kalau tile meleset"] = "Enter 1 / -1 if tiles are off",
    ["Koreksi posisi Y"] = "Position correction Y",
    ["Masuk lagi & lanjut aktivitas kalau terlempar"] = "Rejoin & resume activity if kicked out",
    ["Terlempar dari world"] = "Kicked from world",
    ["World ditutup / di-kick: masuk lagi ke world yang sama"] = "World closed / kicked: rejoin the same world",
    ["Selalu kembali ke world"] = "Always return to world",
    ["Kalau berada di luar world (layar pilih world), masuk lagi otomatis"] = "If outside a world (world select screen), rejoin automatically",
    ["World tujuan"] = "Target world",
    ["Kosongkan = world terakhir yang kamu masuki"] = "Empty = the last world you entered",
    ["NAMAWORLD"] = "WORLDNAME",
    ["Rejoin world sekarang"] = "Rejoin world now",
    ["Keluar lalu masuk lagi, aktivitas dilanjutkan"] = "Leave and rejoin, activity resumes",
    ["Disconnect dari server"] = "Disconnected from server",
    ["Teleport ulang ke game lalu masuk world terakhir"] = "Teleport back to the game and enter the last world",
    ["Jeda sebelum masuk lagi (detik)"] = "Delay before rejoining (seconds)",
    ["URL script (untuk rejoin server)"] = "Script URL (for server rejoin)",
    ["Link raw script ini, supaya jalan lagi setelah teleport. Kosong = pakai autoexec"] =
        "Raw link of this script, so it runs again after teleport. Empty = use autoexec",
    ["Sedang proses masuk world, tunggu dulu"] = "Already entering a world, please wait",
    ["World tujuan belum ada. Isi 'World tujuan' atau masuk world dulu"] = "No target world yet. Fill in 'Target world' or enter a world first",
    -- Discord
    ["Notifikasi Discord"] = "Discord Notifications",
    ["Kirim kabar penting ke channel Discord kamu"] = "Send important updates to your Discord channel",
    ["URL Webhook"] = "Webhook URL",
    ["Channel Discord > Edit > Integrasi > Webhook > Salin URL"] = "Discord channel > Edit > Integrations > Webhook > Copy URL",
    ["Tes kirim"] = "Test send",
    ["Laporan statistik (menit)"] = "Stats report (minutes)",
    ["Kirim statistik sesi tiap X menit. 0 = mati"] = "Send session stats every X minutes. 0 = off",
    ["Mod / Dev / pemain masuk world"] = "Mod / Dev / player entered world",
    ["Aktivitas berhenti (block habis / error)"] = "Activity stopped (out of blocks / error)",
    ["Quest diklaim / redeem berhasil"] = "Quest claimed / redeem successful",
    ["Terlempar / disconnect / masuk lagi"] = "Kicked / disconnected / rejoined",
    ["Pabrik drop seed / Dirt Farm selesai / berhenti"] = "Factory dropped seeds / Dirt Farm done / stopped",
    ["Isi URL webhook dulu"] = "Fill in the webhook URL first",
    ["Pesan tes masuk antrian"] = "Test message queued",
    ["URL webhook tidak valid"] = "Invalid webhook URL",
    ["Tes notifikasi dari Xoercy.net"] = "Test notification from Xoercy.net",
    -- pilihan dropdown
    ["Kiri → Kanan"] = "Left → Right", ["Semua pemain"] = "All players", ["Semua"] = "All",
    ["Depan"] = "Front", ["Break saja"] = "Break only", ["Place saja"] = "Place only",
    ["(memuat...)"] = "(loading...)", ["(inventori kosong)"] = "(inventory empty)",
    ["(inventori belum terbaca)"] = "(inventory not read yet)",
    ["(inventori kosong / belum terbaca)"] = "(inventory empty / not read yet)",
    ["Channel chat world belum ada (masuk world dulu)"] = "World chat channel not found (enter a world first)",
    ["Daftar pesan kosong"] = "Message list is empty",
    ["Inventori penuh"] = "Inventory full",
    ["Tanya bahasa saat execute"] = "Ask language on execute",
    ["Execute ulang untuk ganti bahasa / Re-execute to apply"] = "Re-execute to apply the new language",
    ["Munculkan pilihan bahasa tiap execute"] = "Show the language choice on every execute",
    -- Grid
    ["Grid Tile"] = "Tile Grid", ["Bersihkan pilihan"] = "Clear selection",
    ["Tile Break Pabrik"] = "Factory Break Tiles", ["START PABRIK"] = "START FACTORY", ["STOP PABRIK"] = "STOP FACTORY",
}

-- Frasa untuk teks yang berubah-ubah (status, notifikasi, pesan Discord)
I18N.PH = {
    { "Data world belum ketemu", "World data not found" }, { "Data drop belum ketemu", "Drop data not found" },
    { "Data pohon belum ketemu", "Tree data not found" }, { "Data pohon tidak ketemu", "Tree data not found" },
    { "Tekan 'Hubungkan ke game'", "Press 'Connect to game'" }, { "Hubungkan ke game", "Connect to game" },
    { "Kamu belum masuk world", "You are not in a world yet" }, { "belum masuk world", "not in a world yet" },
    { "tidak di world", "not in a world" },
    { "Menunggu karakter / world...", "Waiting for character / world..." },
    { "Menunggu pohon siap", "Waiting for trees to be ready" }, { "Menunggu", "Waiting" },
    { "Dihentikan karena", "Stopped because" }, { "Dihentikan", "Stopped" }, { "dimulai", "started" },
    { "hubungkan ulang ke game", "reconnecting to game" },
    { "Dijeda Penjaga", "Paused by Guard" }, { "Dijeda", "Paused" }, { "Waspada", "Alert" }, { "Ada:", "Present:" },
    { "Aman", "Safe" }, { "Pemain di world", "Players in world" }, { "Staff online di server", "Staff online on server" },
    { "Terdeteksi", "Detected" }, { "kali", "times" }, { "tidak ada", "none" },
    { "pemain diabaikan", "players ignored" },
    { "Masuk world", "Entered world" }, { "Keluar world", "Leave world" },
    { "Masuk lagi dalam", "Rejoining in" }, { "Masuk lagi ke", "Rejoining" }, { "Masuk lagi berhasil", "Rejoined" },
    { "Masuk lagi", "Rejoin" }, { "Masuk ke", "Entering" }, { "Masih ada", "Still here:" }, { "Keluar lagi", "Leaving again" },
    { "Sudah keluar world", "Already left the world" }, { "lanjut otomatis mati", "auto resume off" },
    { "Di luar world", "Outside the world" }, { "Mereka sudah pergi", "They left" }, { "Lanjut dalam", "Resuming in" },
    { "Sudah aman", "Safe now" }, { "World aman", "World is safe" }, { "World sudah beda", "Different world" },
    { "aktivitas tidak dilanjutkan", "activity not resumed" }, { "aktivitas dilanjutkan", "activity resumed" },
    { "aktivitas hanya dijeda", "activity only paused" },
    { "lanjut aktivitas", "resuming activity" }, { "Lanjut aktivitas", "Resuming activity" },
    { "Gagal balik ke posisi farm", "Failed to return to farm position" },
    { "Auto Farm tidak dilanjutkan", "Auto Farm not resumed" },
    { "Jalan balik ke posisi farm", "Walking back to farm position" },
    { "Jalan ke posisi break", "Walking to break position" }, { "Jalan ke posisi drop", "Walking to drop position" },
    { "Cari jalan A* ke", "Finding A* path to" }, { "Jalan ke", "Walking to" }, { "Lompati lubang ke", "Jumping gap to" },
    { "Lompat ke", "Jumping to" }, { "Turun ke", "Dropping down to" }, { "Naik pakai block ke", "Climbing with block to" },
    { "Taruh block pijakan", "Placing scaffold block" },
    { "di bawahnya berbahaya", "dangerous below" }, { "di bawahnya jurang", "pit below" },
    { "Lewati pijakan", "Skip foothold" }, { "Lewati", "Skip" },
    { "Pukul", "Hit" }, { "Pecah", "Broke" }, { "Panen", "Harvest" }, { "Tanam", "Plant" },
    { "Pasang Dirt Farm: sisa", "Placing Dirt Farm: remaining" }, { "Pasang", "Place" },
    { "Gali: sisa", "Digging: remaining" }, { "Gali", "Dig" }, { "Pukul", "Punch" },
    { "Tile Break Dirt Farm", "Dirt Farm Break Tiles" }, { "START DIRT FARM", "START DIRT FARM" }, { "STOP DIRT FARM", "STOP DIRT FARM" },
    { "Semua vending item terpilih sudah kosong", "All vendings of the selected items are empty" },
    { "semua item yang bisa dijual", "all sellable items" },
    { " - coba lagi", " - retrying" }, { "Tambah stock gagal:", "Adding stock failed:" },
    { "Menjauh dari drop sendiri supaya bisa dipungut", "Stepping away from own drops so they can be picked up" },
    { "Item terpilih sudah habis. Tidak diambil (bukan item terpilih):", "Selected items are empty. Not taken (not selected):" },
    { "Hapus pilihan item untuk ambil semua", "Clear the item selection to take everything" }, { "Cek ulang isi vending...", "Re-checking vending contents..." },
    { "Daftar item gagal dimuat:", "Item list failed to load:" }, { "tidak terbaca", "not readable" },
    { "Vending milikmu di", "Your vendings in" },
    { "Jalan ke posisi drop vending", "Walking to the vending drop position" },
    { "Tidak bisa jalan ke posisi drop vending", "Can't reach the vending drop position" },
    { "Tas penuh: atur titik drop vending (WORLD / WORLD:ID / simpan posisi XY)", "Backpack full: set the vending drop point (WORLD / WORLD:ID / save XY position)" },
    { "Daftar item:", "Item list:" }, { "Item dipilih:", "Item selected:" },
    { "Pegang dulu block / seed di tas game (bukan tool)", "Hold a block / seed in the game backpack first (not a tool)" },
    { "Pilihan item dihapus: semua item", "Item selection cleared: all items" },
    { "Posisi drop vending", "Vending drop position" }, { "Posisi drop vending dihapus", "Vending drop position cleared" },
    { "(titik kedatangan)", "(arrival point)" }, { "dropdown belum dibuat", "dropdown not created yet" },
    { "refresh gagal", "refresh failed" }, { "tas", "bag" },
    { "Vending item terpilih penuh / belum ada yang menjual item terpilih", "Vendings of the selected items are full / none sells them yet" },
    { "Fungsi animasi game tidak ketemu (tekan 'Hubungkan ke game')", "Game animation function not found (press 'Connect to game')" },
    { "Animasi", "Animation" }, { "(belum ada item)", "(no items yet)" }, { "| jenis:", "| type:" },
    { ": semua |", ": all |" }, { "jenis: Semua", "type: All" },
    { "Block saja", "Blocks only" }, { "Seed saja", "Seeds only" },
    { "Posisi break produksi", "Production break position" }, { "otomatis", "automatic" },
    { "kanan karakter, dekat ujung baris", "right of the character, near the row end" },
    { "grid Dirt Farm", "Dirt Farm grid" }, { "posisi break Dirt Farm", "Dirt Farm break position" },
    { "Ke vending", "To vending" }, { "): tambah", "): add" }, { "): ambil", "): take" },
    { "Gagal tambah stock di", "Failed to add stock at" }, { "Tidak bisa ke vending", "Can't reach vending" },
    { "Semua vending penuh / belum ada vending yang menjual item", "All vendings full / none sells an item yet" },
    { "Menunggu drop baru di", "Waiting for new drops in" }, { "untuk isi stock", "to restock" },
    { "Pergi ke titik drop", "Going to drop point" }, { "Gagal ke titik drop", "Failed to reach drop point" },
    { "Semua vending sudah kosong", "All vendings are empty" }, { "Ambil", "Take" },
    { "Selesai, ada vending yang gagal diambil", "Done, some vendings could not be emptied" },
    { "Vending kosong, tapi drop gagal", "Vendings empty, but dropping failed" },
    { "Tas penuh oleh item lain, kosongkan tas dulu", "Backpack is full of other items, clear it first" },
    { "Drop gagal", "Drop failed" }, { "Tambah stock gagal terus", "Adding stock keeps failing" },
    { "Gagal pulang ke world vending", "Failed to return to the vending world" },
    { "ambil drop", "to pick drops" },
    { "Tas penuh: atur titik drop vending (WORLD atau WORLD:ID)", "Backpack full: set the vending drop point (WORLD or WORLD:ID)" },
    { "Tidak ada vending milikmu di world ini (jalankan di world vending)", "No vending of yours in this world (run it in the vending world)" },
    { "Fungsi vending game tidak ketemu", "Game vending function not found" },
    { "milikmu di world ini | isi", "yours in this world | stocked" }, { "kosong", "empty" },
    { "diambil", "taken" },
    { "tile gali belum terjangkau, dicoba lagi", "dig tiles not reachable yet, retrying" },
    { "tile gali dilewati", "dig tiles skipped" }, { "Bersihkan drop di Dirt Farm", "Cleaning up drops on the Dirt Farm" },
    { "Ambil drop block sisa galian", "Picking up leftover dug blocks" },
    { "Bersihkan drop sisa galian (per baris)", "Cleaning up leftover dug drops (row by row)" },
    { "Ambil drop sisa di Dirt Farm (per baris)", "Picking up leftover drops on the Dirt Farm (row by row)" },
    { "Bersihkan drop di Dirt Farm (per baris)", "Cleaning up drops on the Dirt Farm (row by row)" },
    { "Bersihkan drop baris y", "Cleaning drops on row y" },
    { "Block habis, produksi 1 baris dulu", "Out of blocks, producing on 1 row first" },
    { "lanjut pasang", "resuming placing" }, { "sisakan", "keep" }, { "baris y", "row y" },
    { "Jalan ke posisi pasang-pecah", "Walking to the place-break spot" },
    { "Naik tangga ke", "Climbing stairs to" }, { "belum terjangkau, dilewati sebentar", "not reachable yet, skipped for a while" },
    { "Tidak ada baris Dirt Farm (cek X awal / X akhir / Y baris atas)", "No Dirt Farm rows (check start X / end X / top row Y)" },
    { "Belum ada baris lengkap", "No complete row yet" }, { "seed-nya tidak ketemu", "its seed was not found" },
    { "celah, tangga, background", "gaps, stairs, background" }, { "selesai", "done" },
    { "Produksi block", "Producing blocks" }, { "total butuh", "total needed" },
    { "Dirt Farm selesai", "Dirt Farm finished" }, { "Block cukup", "Enough blocks" }, { "mulai pasang", "starting to place" },
    { "Block habis, masih kurang", "Out of blocks, still short" }, { "Seed & block habis", "Seeds & blocks used up" },
    { "tidak ada pohon tumbuh", "no trees growing" }, { "Butuh", "Need" }, { "Seed habis", "Out of seeds" },
    { "seed-nya tidak ketemu", "its seed was not found" }, { "Block kurang", "Blocks short" },
    { "Sisa tile belum terjangkau / terhalang, dicoba lagi", "Remaining tiles unreachable / blocked, retrying" },
    { "Dirt Farm penuh, menunggu", "Dirt Farm is full, waiting" }, { "Bukan di world pabrik", "Not in the factory world" },
    { "menunggu...", "waiting..." }, { "Pergi ke", "Going to" }, { "untuk drop", "to drop" }, { "Pulang ke", "Returning to" },
    { "Gagal pulang ke world pabrik", "Failed to return to factory world" }, { "Drop gagal", "Drop failed" },
    { "tidak bisa drop di posisi ini", "can't drop at this position" },
    { "tidak bisa jalan ke posisi drop", "can't walk to the drop position" },
    { "Posisi drop belum diatur", "Drop position not set" }, { "drop dilewati", "drop skipped" },
    { "Posisi drop dihapus", "Drop position cleared" }, { "Posisi drop", "Drop position" }, { "Posisi break", "Break position" },
    { "di posisi pabrik", "at the factory position" }, { "Pabrik berhenti", "Factory stopped" },
    { "Bangun Dirt Farm", "Build Dirt Farm" }, { "Pabrik", "Factory" }, { "Penjaga", "Guard" }, { "Dirt Farm", "Dirt Farm" },
    { "Gagal masuk lagi ke", "Failed to rejoin" }, { "Gagal masuk", "Failed to enter" }, { "Gagal keluar world", "Failed to leave world" },
    { "Dicoba lagi nanti", "Will retry later" }, { "dicoba lagi", "retrying" },
    { "Gagal splice", "Splice failed" }, { "ditolak server", "rejected by server" }, { "Splice jadi", "Spliced into" },
    { "Menunggu tile Grid kosong (panen dulu pohonnya)", "Waiting for empty Grid tiles (harvest the trees first)" },
    { "Seed A habis, tidak ada pohon A yang bisa di-splice", "Seed A used up, no A trees to splice" },
    { "tidak ada tempat tanam / pohon untuk di-splice", "no planting spot / tree to splice" },
    { "Karakter tidak ditemukan (keluar world?)", "Character not found (left the world?)" },
    { "di inventori habis", "in inventory is used up" }, { "Auto Farm berhenti", "Auto Farm stopped" },
    { "Auto Clear berhenti", "Auto Clear stopped" }, { "Farmer berhenti", "Farmer stopped" },
    { "Inventori penuh", "Inventory full" }, { "tidak bisa diambil lagi", "can't be picked up anymore" },
    { "Laporan statistik", "Stats report" }, { "Quest diklaim", "Quest claimed" }, { "Redeem berhasil", "Redeem successful" },
    { "Redeem gagal", "Redeem failed" }, { "Terlempar dari world", "Kicked from world" }, { "Terlempar dari", "Kicked from" },
    { "Kembali otomatis", "Auto return" }, { "berhasil", "succeeded" },
    { "Rejoin: menunggu masuk", "Rejoin: waiting to enter" }, { "Rejoin: gagal masuk", "Rejoin: failed to enter" },
    { "Disconnect dari server", "Disconnected from server" }, { "script tidak di-queue", "script not queued" },
    { "Berhasil masuk lagi", "Rejoined" }, { "World tujuan", "Target world" },
    { "Mode diganti, nyalakan lagi", "Mode changed, turn it on again" }, { "World sudah bersih!", "World is clean!" },
    { "Block pijakan belum dipilih / habis: jalan tanpa block pijakan", "Scaffold block not selected / empty: moving without scaffold" },
    { "Auto Harvest tidak bisa cek pohon siap", "Auto Harvest can't check ready trees" },
    { "Aktifkan Auto Harvest atau Auto Plant", "Enable Auto Harvest or Auto Plant" },
    { "Pilih seed dulu untuk Auto Plant", "Select a seed for Auto Plant first" },
    { "Pilih seed pabrik dulu", "Select a factory seed first" }, { "Block dari seed ini tidak ketemu", "Block for this seed not found" },
    { "Atur Dirt Farm dulu", "Set up the Dirt Farm first" }, { "Pilih block padat untuk Dirt Farm", "Select a solid block for the Dirt Farm" },
    { "Pilih Seed A dan Seed B dulu", "Select Seed A and Seed B first" }, { "Seed A dan Seed B harus beda", "Seed A and Seed B must differ" },
    { "Kombinasi ini tidak bisa di-splice", "This combination can't be spliced" },
    { "Pilih tile dulu di Grid Tile", "Select tiles in the Tile Grid first" }, { "Pilih block dari inventori", "Select a block from inventory" },
    { "Hentikan Auto Farm / Clear / Farmer dulu", "Stop Auto Farm / Clear / Farmer first" },
    { "atau nyalakan Keliling world", "or turn on Roam world" },
    { "Kontrol gerak game (WorldMenu.isDown) tidak ketemu", "Game movement control (WorldMenu.isDown) not found" },
    { "Fungsi pukul game belum ketemu", "Game punch function not found" },
    { "Seed habis: atur posisi & tile break di tab Pabrik supaya bisa dapat seed", "Out of seeds: set break position & tiles in the Factory tab to get seeds" },
    { "Config dihapus. Execute ulang untuk default", "Config deleted. Re-execute for defaults" },
    { "Config dimuat", "Config loaded" }, { "Belum ada config", "No config yet" }, { "Tersimpan", "Saved" },
    { "Executor tidak bisa simpan file", "Executor can't save files" }, { "Executor tidak bisa hapus file", "Executor can't delete files" },
    { "Executor tidak punya fungsi request", "Executor has no request function" },
    { "Gagal simpan file", "Failed to save file" }, { "Gagal hapus file", "Failed to delete file" },
    { "Gagal kirim", "Failed to send" }, { "Terkirim", "Sent" }, { "Antrian", "Queue" },
    { "Gagal buka", "Failed to open" }, { "Gagal", "Failed" },
    -- label status
    { "BERHENTI", "STOPPED" }, { "JALAN", "RUNNING" }, { "fase", "phase" }, { "PANEN", "HARVEST" }, { "TANAM", "PLANT" },
    { "TUNGGU", "WAIT" }, { "TIDAK terbaca (harvest mati)", "NOT readable (harvest off)" }, { "terbaca", "readable" },
    { "TIDAK", "NO" }, { "cadangan", "fallback" }, { "Inventori", "Inventory" }, { "Posisi", "Position" },
    { "Karakter", "Character" }, { "Aksi", "Action" }, { "Baris", "Row" }, { "Pohon", "Trees" }, { "Pijakan", "Scaffold" },
    { "Pemain", "Players" }, { "belum dipilih", "not selected" }, { "belum diatur", "not set" }, { "ditolak", "rejected" },
    { "Bentuk", "Shape" }, { "baris", "rows" }, { "jarak", "spacing" }, { "tangga", "stairs" }, { "punya", "have" },
    { "butuh", "need" }, { "kurang", "short" }, { "cukup", "enough" }, { "Terpasang", "Placed" },
    { "terhalang block lain", "blocked by other blocks" }, { "Celah tanam terisi block", "Planting gaps filled with blocks" },
    { "bersihkan dulu", "clear it first" }, { "Celah tanam: bersih", "Planting gaps: clear" }, { "Seed block", "Block seed" },
    { "Hasil", "Result" }, { "panen", "harvest" }, { "tanam", "plant" }, { "di-drop", "dropped" }, { "sisakan", "keep" },
    { "drop saat", "drop at" }, { "world ini", "this world" }, { "pintu", "door" }, { "Lama sesi", "Session time" },
    { "Block pecah", "Blocks broken" }, { "Block di-place", "Blocks placed" }, { "Drop diambil", "Drops collected" },
    { "Item terbanyak", "Top items" }, { "Selesai", "Done" }, { "diklaim script", "claimed by script" },
    { "Quest baru dalam", "New quests in" }, { "Quest belum bisa diambil", "Quests not available yet" },
    { "Gagal ambil quest", "Failed to get quests" }, { "Gagal ambil daftar code", "Failed to get code list" },
    { "Pesan terakhir", "Last message" }, { "Cek lagi dalam", "Checking again in" }, { "detik", "seconds" },
    { "Auto klaim mati", "Auto claim off" }, { "Code aktif", "Active codes" }, { "sudah ditukar", "redeemed" },
    { "ditukar script", "redeemed by script" }, { "Auto redeem mati", "Auto redeem off" },
    { "Redeem sedang ditutup", "Redeem is closed" }, { "Block depan", "Front blocks" }, { "tumpukan", "piles" },
    { "siap panen", "ready" }, { "tumbuh", "growing" }, { "Scan terakhir", "Last scan" }, { "siap", "ready" },
    { "berikut", "next" }, { "Tidak ada yang cocok", "No matches" }, { "Kosong", "Empty" }, { "Tidak ada pohon", "No trees" },
    { "item lain", "more items" }, { "jenis lain", "more types" }, { "pakai Cari item", "use Search item" },
    { "(pohon)", "(tree)" }, { "Di-recycle", "Recycled" }, { "Item dipilih", "Items selected" }, { "Ditanam", "Planted" },
    { "tidak bisa di-splice", "can't be spliced" }, { "Pilih Seed A dan Seed B", "Select Seed A and Seed B" },
    { "Menghitung...", "Calculating..." }, { "Mulai...", "Starting..." }, { "Lanjut aktivitas...", "Resuming activity..." },
    { "data pemain belum ketemu", "player data not found" }, { "belum ketemu", "not found" },
    { "tidak ketemu", "not found" }, { "ketemu", "found" }, { "tekan", "press" },
    { "tidak ada block padat di inventori", "no solid blocks in inventory" },
    { "tidak ada seed di inventori", "no seeds in inventory" }, { "tidak ada pohon", "no trees" },
    { "tidak ada tempat tanam", "no planting spot" },
    { "Y baris atas", "top row Y" }, { "baris atas", "top row" }, { "Y awal", "start Y" }, { "X awal", "start X" },
    { "jumlah baris", "row count" }, { "masuk lagi dalam", "rejoining in" }, { "masuk ke", "entering" },
    { "dalam", "in" }, { "Executor tidak punya", "Executor has no" },
    { "tidak bisa dijangkau / dipecah", "can't be reached / broken" }, { "Sisa", "Remaining" },
    { "dilewati, coba ulang", "skipped, retrying" }, { "Gagal membaca pengaturan", "Failed to read settings" },
    { "balasan kosong", "empty reply" }, { "fungsi drop game tidak ketemu", "game drop function not found" },
    { "fungsi masuk world tidak ketemu", "game enter-world function not found" },
    { "fungsi splice game tidak ketemu", "game splice function not found" },
    { "gagal masuk", "failed to enter" }, { "nama world tidak diketahui", "unknown world name" },
    { "tidak bisa ke server", "can't reach the server" }, { "tunggu", "wait" },
    { "world penuh / dikunci / gagal", "world full / locked / failed" }, { "aman", "safe" }, { "Fase", "Phase" },
    { "Titik drop belum diatur (tab Titik Drop), drop dilewati", "Drop point not set (Drop Point tab), drop skipped" },
    { "Ambil hasil panen...", "Picking up harvest..." }, { "Lanjut Auto Farm", "Resuming Auto Farm" },
    { "Auto Farm dihentikan", "Auto Farm stopped" }, { "Gagal pulang ke world farmer", "Failed to return to farmer world" },
    { "Gagal pulang ke world farm", "Failed to return to farm world" },
    { "Sesi break tanpa aksi: cek posisi & tile break (dicoba lagi 1 menit)",
        "Break session had no action: check break position & tiles (retry in 1 minute)" },
    { "pohon siap belum terjangkau, dicoba lagi", "ready trees not reachable yet, retrying" },
    { "Seed hampir penuh", "Seeds almost full" },
    { "atur titik drop & nyalakan Auto drop seed", "set a drop point & turn on Auto drop seed" },
    { "Pasang & pecah", "Place & break" }, { "untuk dapat seed", "to get seeds" },
    { "Seed habis & tidak ada tempat pasang-pecah di samping karakter",
        "Out of seeds & no spot beside the character to place and break" },
    { "Tidak ada tempat tanam, menunggu", "No planting spot, waiting" },
    { "drop di titik ini tidak di-collect lagi", "drops at this point are not collected again" },
    { "titik kedatangan", "arrival point" }, { "hasil panen", "harvest" }, { "sisakan seed", "keep seeds" },
    { "Dipakai", "Used by" }, { "Di-drop", "Dropped" }, { "Catatan", "Note" }, { "Titik", "Point" },
    { "Produksi", "Production" }, { "Drop seed", "Seed drop" },
    { "Tidak ada baris yang muat (Y atas terlalu bawah). Berdiri di pojok kiri-ATAS Dirt Farm lalu tekan 'Pakai posisi karakter'",
        "No rows fit (top Y too low). Stand at the TOP-LEFT corner of the Dirt Farm, then press 'Use character position'" },
    { "tidak ada baris yang muat (Y atas terlalu bawah)", "no rows fit (top Y too low)" },
    { "berdiri di pojok kiri-atas lalu tekan 'Pakai posisi karakter'", "stand at the top-left corner, then press 'Use character position'" },
    { "Tidak bisa ke awal Dirt Farm", "Can't reach the Dirt Farm start" }, { "Pecah anak tangga", "Breaking stair step" },
    { "Pasang anak tangga", "Placing stair step" }, { "Turun ke anak tangga", "Stepping down to stair step" },
    { "Bersihkan tile Dirt Farm", "Clearing Dirt Farm tile" }, { "Ambil drop", "Picking up drop" },
    { "1 kosong per baris, tangga kiri & kanan", "1 gap per row, stairs on left & right" },
    { "titik drop belum diatur", "drop point not set" }, { "otomatis saat", "automatic at" },
    { "Dipakai: Pabrik (seed) & Auto Farm (otomatis saat item ~190)",
        "Used by: Factory (seeds) & Auto Farm (automatic when an item reaches ~190)" },
    { "saat", "at" },
    { "Mati", "Off" }, { "mati", "off" }, { "pohon siap", "trees ready" }, { "pohon", "trees" },
    { "di-recycle", "recycled" }, { "di-splice", "spliced" }, { "di-place", "placed" }, { "di-queue", "queued" }, { "habis", "used up" }, { "dan", "and" }, { "atau", "or" }, { "dari", "from" }, { "untuk", "for" },
    { "sudah", "already" }, { "belum", "not yet" }, { "lagi", "again" }, { "di", "at" }, { "ke", "to" },
}

-- Pola tambahan (format waktu "1j 2m 3d" -> "1h 2m 3s", "/jam" -> "/hour")
I18N.RAW = {
    { "(%d+)j (%d+)m (%d+)d", "%1h %2m %3s" },
    { "(%d+)m (%d+)d", "%1m %2s" },
    { "(%d+)j (%d+)m", "%1h %2m" },
    { "/jam", "/hour" },
    { "(%d+) dtk", "%1 s" },
}

function I18N.prep()
    local list = {}
    for _, p in ipairs(I18N.PH) do
        if p[1] ~= p[2] then
            local pat = p[1]:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
            if p[1]:match("^%w") then pat = "%f[%w]" .. pat end
            if p[1]:match("%w$") then pat = pat .. "%f[%W]" end
            list[#list + 1] = { pat, (p[2]:gsub("%%", "%%%%")), #p[1] }
        end
    end
    table.sort(list, function(a, b) return a[3] > b[3] end)
    I18N.list = list
end

-- Terjemahkan teks (kalau bahasa = English)
function I18N.T(s)
    if I18N.Lang ~= "en" or type(s) ~= "string" or s == "" then return s end
    local e = I18N.EN[s]
    if e then return e end
    if not I18N.list then I18N.prep() end
    for _, r in ipairs(I18N.list) do s = s:gsub(r[1], r[2]) end
    for _, r in ipairs(I18N.RAW) do s = s:gsub(r[1], r[2]) end
    return s
end

-- Teks pilihan dropdown: hanya terjemahan utuh (nama item game tidak diubah)
function I18N.V(s)
    if I18N.Lang ~= "en" or type(s) ~= "string" then return s end
    return I18N.EN[s] or s
end

-- Bungkus objek WindUI: judul, deskripsi, pilihan dropdown & isi status ikut diterjemahkan
I18N.Backs = setmetatable({}, { __mode = "k" })

local function mapList(list, back)
    local out = {}
    for i, val in ipairs(list) do
        local tr = I18N.V(val)
        out[i] = tr
        if type(tr) == "string" then back[tr] = val end
    end
    return out
end

function I18N.wrap(obj)
    if I18N.Lang ~= "en" or type(obj) ~= "table" then return obj end
    return setmetatable({}, {
        __index = function(_, k)
            local v = obj[k]
            if type(v) ~= "function" then return v end
            return function(_, cfg, ...)
                local back
                if k == "Dropdown" and type(cfg) == "table" then
                    back = {}
                    if type(cfg.Values) == "table" then cfg.Values = mapList(cfg.Values, back) end
                    if type(cfg.Value) == "string" then
                        cfg.Value = I18N.V(cfg.Value)
                    elseif type(cfg.Value) == "table" then
                        cfg.Value = mapList(cfg.Value, back)
                    end
                    local cb = cfg.Callback
                    if cb then
                        -- tampil dalam English, callback tetap terima teks asli
                        cfg.Callback = function(opt, ...)
                            if type(opt) == "string" then
                                opt = back[opt] or opt
                            elseif type(opt) == "table" then
                                local o2 = {}
                                for i, x in ipairs(opt) do o2[i] = back[x] or x end
                                opt = o2
                            end
                            return cb(opt, ...)
                        end
                    end
                elseif (k == "Refresh" or k == "Select") and I18N.Backs[obj] then
                    local b = I18N.Backs[obj]
                    if type(cfg) == "table" then
                        cfg = mapList(cfg, b)
                    elseif type(cfg) == "string" then
                        cfg = I18N.V(cfg)
                    end
                end
                if type(cfg) == "table" and k ~= "Refresh" and k ~= "Select" and cfg[1] == nil then
                    for _, f in ipairs({ "Title", "Desc", "Placeholder", "Content" }) do
                        if type(cfg[f]) == "string" then cfg[f] = I18N.T(cfg[f]) end
                    end
                elseif type(cfg) == "string" and (k == "SetDesc" or k == "SetTitle") then
                    cfg = I18N.T(cfg)
                end
                local r = v(obj, cfg, ...)
                if back and type(r) == "table" then I18N.Backs[r] = back end
                if type(r) == "table" and r ~= obj then return I18N.wrap(r) end
                return r
            end
        end,
    })
end
end)() end

local function notify(title, content, dur)
    task.defer(function()
        pcall(function()
            WindUI:Notify({ Title = I18N.T(title), Content = I18N.T(content), Duration = dur or 3, Icon = "info" })
        end)
    end)
end

---------------------------------------------------------------------
-- CONFIG: simpan & muat pengaturan otomatis
---------------------------------------------------------------------
-- Cara kerja:
--   1. Saat execute, file config dibaca lalu nilainya dipasang ke pengaturan
--      SEBELUM UI dibuat, jadi tombol & slider langsung tampil sesuai config.
--   2. Tiap 3 detik pengaturan sekarang dibandingkan dengan yang terakhir disimpan.
--      Ada yang berubah -> langsung disimpan (auto save).
--   3. File per akun: workspace/KzoyzOpus/config_<UserId>.json
--   Yang tidak disimpan: tombol jalan (Auto Farm / Clear / Farmer / Chat), fly & inf jump.
local Config = {
    AutoSave = true,
    Paused = false,      -- true setelah reset (supaya file tidak dibuat lagi)
    Folder = "KzoyzOpus",
    Data = {},           -- isi file saat execute
    List = {},           -- tabel pengaturan yang disimpan
    LastJson = nil,
    Status = "-",
}

do (function() -- fungsi sendiri: variabel di dalam tidak ikut batas 200 local
    local HttpService = game:GetService("HttpService")
    local canFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    Config.CanFile = canFile
    Config.Path = Config.Folder .. "/config_" .. tostring(LocalPlayer.UserId) .. ".json"

    local function read()
        if not canFile then return nil end
        local okE, exists = pcall(isfile, Config.Path)
        if not okE or not exists then return nil end
        local okR, raw = pcall(readfile, Config.Path)
        if not okR or type(raw) ~= "string" then return nil end
        local okD, data = pcall(HttpService.JSONDecode, HttpService, raw)
        if okD and type(data) == "table" then return data end
        return nil
    end

    local loaded = read()
    Config.Found = loaded ~= nil
    Config.Data = loaded or {}
    if Config.Data.AutoSave == false then Config.AutoSave = false end
    Config.Status = Config.Found and "Config dimuat" or (canFile and "Belum ada config" or "Executor tidak bisa simpan file")

    -- Daftarkan tabel pengaturan. Nilai dari file langsung dipasang
    -- (kecuali key di 'later', dipasang sendiri setelah terhubung ke game).
    function Config.add(name, tbl, keys, later)
        table.insert(Config.List, { name = name, tbl = tbl, keys = keys })
        local saved = Config.Data[name]
        if type(saved) ~= "table" then return end
        for _, k in ipairs(keys) do
            local v, cur = saved[k], tbl[k]
            if v ~= nil and not (later and later[k]) and (cur == nil or type(v) == type(cur)) then
                tbl[k] = v
            end
        end
    end

    function Config.saved(name, key)
        local t = Config.Data[name]
        return type(t) == "table" and t[key] or nil
    end

    local function collect()
        local out = { AutoSave = Config.AutoSave, Version = 1 }
        for _, e in ipairs(Config.List) do
            local t = {}
            for _, k in ipairs(e.keys) do t[k] = e.tbl[k] end
            out[e.name] = t
        end
        return out
    end

    function Config.save(force)
        if not canFile then
            Config.Status = "Executor tidak bisa simpan file"
            return false
        end
        if Config.Paused and not force then return false end
        local okJ, json = pcall(HttpService.JSONEncode, HttpService, collect())
        if not okJ then
            Config.Status = "Gagal membaca pengaturan"
            return false
        end
        if not force and json == Config.LastJson then return true end
        if type(isfolder) == "function" and type(makefolder) == "function" then
            local okF, has = pcall(isfolder, Config.Folder)
            if okF and not has then pcall(makefolder, Config.Folder) end
        end
        local ok = pcall(writefile, Config.Path, json)
        if ok then
            Config.LastJson = json
            Config.Paused = false
            Config.Status = "Tersimpan " .. os.date("%H:%M:%S")
        else
            Config.Status = "Gagal simpan file"
        end
        return ok
    end

    -- Hapus file config (execute ulang = kembali ke default)
    function Config.reset()
        Config.Paused = true
        Config.LastJson = nil
        if canFile and type(delfile) == "function" then
            local ok = pcall(delfile, Config.Path)
            Config.Status = ok and "Config dihapus. Execute ulang untuk default" or "Gagal hapus file"
            return ok
        end
        Config.Status = "Executor tidak bisa hapus file"
        return false
    end

    function Config.start()
        -- tandai kondisi sekarang sebagai "sudah tersimpan" kalau sama dengan file
        if Config.Found then
            local okJ, json = pcall(HttpService.JSONEncode, HttpService, collect())
            if okJ then Config.LastJson = json end
        end
        task.spawn(function()
            while alive() do
                task.wait(3)
                if Config.AutoSave and alive() then Config.save(false) end
            end
        end)
    end
end)() end

Config.add("Farm", State, {
    "Mode", "PlaceMs", "BreakMs", "AfterBreakMs", "HitsOverride", "SelectedId", "Offsets",
    "CalibX", "CalibY", "AntiAfk", "MutePunch", "Visual", "LiteMode", "AutoCollect", "MultiTarget",
    "CollectAround", "CollectRadius", "CollectMode",
})
Config.add("Clear", Clear, { "UseBlock", "ScaffoldId", "Collect", "Sweep" })
Config.add("Farmer", Farmer, {
    "Harvest", "HarvestOnly", "Plant", "Collect", "UseBlock", "ScaffoldId", "HarvestMs", "PlantMs", "SeedId",
})
-- Config lama belum memiliki pilihan fokus panen. Saat pertama memakai
-- versi ini, pilihan awal tetap harvest saja, tanpa tanam / auto drop.
Farmer.Drop = false
if Farmer.HarvestOnly then Farmer.Harvest, Farmer.Plant = true, false end
-- update 1084: game memberi jeda minimal antar aksi (place ~0.135 dtk, pukul ~0.19 dtk)
State.PlaceMs = math.max(State.PlaceMs, 140)
State.BreakMs = math.max(State.BreakMs, 200)
Farmer.HarvestMs = math.max(Farmer.HarvestMs, 140)
Farmer.PlantMs = math.max(Farmer.PlantMs, 140)
Config.add("Misc", Misc, { "Speed" })
Config.add("Chat", Spam, { "Texts", "IntervalSec" })
Config.add("Lahan", Land, { "X0", "X1", "Y0", "Picture", "Margin" })
Config.add("Bangun", Build, { "PutId", "PutPoint", "BlockId", "ThenPabrik", "FindSeed", "BreakX", "BreakY", "Tiles" })
-- Auto Break: hanya memecah item pilihan di dalam area yang ditandai
Build.AB = { X1 = -1, Y1 = -1, X2 = -1, Y2 = -1, World = "", Items = {}, Ms = 195,
    Status = "-", Broken = 0, Run = 0 }
Config.add("Break", Build.AB, { "X1", "Y1", "X2", "Y2", "World", "Items", "Ms" })
-- Clear World multi-tile: offset "dx,dy" dari karakter (dx positif = arah depan)
Build.CW = { Tiles = { "1,0", "2,0", "1,1" }, Max = 3, Ms = 200, Gap = 0,
    Dir = 1, Active = {}, Rejected = 0, Show = false }
Config.add("ClearMulti", Build.CW, { "Tiles", "Max", "Ms", "Gap" })
Config.add("Vending", Vend, { "Mode", "Point", "Items", "DropX", "DropY" })
Config.add("Pabrik", Pabrik, {
    "SeedId", "WholeWorld", "Tiles", "BreakX", "BreakY",
    "Drop", "Keep", "DropAt", "DropWorld", "DropX", "DropY",
})
Config.add("Bahasa", I18N, { "Saved", "Ask" })
I18N.Lang = (I18N.Saved == "en") and "en" or "id"
-- versi Dirt Farm saja: pengaturan fitur lain di config lama dimatikan
Misc.Speed, Misc.InfJump, Misc.Ghost, Misc.CustomName = 100, false, false, false
State.AutoCollect, State.CollectAround, State.CollectMode, State.HitsOverride = false, false, "Sentuhan", 0
Build.ThenPabrik, Build.BreakX, Build.BreakY, Build.Tiles = false, -1, -1, {}

-- (statistik & webhook Discord dibuang; disisakan supaya kode lama tidak error)
local Stats = { Items = {} }
local Hook = { LastFull = {}, send = function() end }

---------------------------------------------------------------------
-- CARI DATA & FUNGSI GAME (getgc)
---------------------------------------------------------------------
local function getconsts(fn)
    -- Sebagian executor menyediakan API debug yang mengembalikan tabel kosong.
    -- Coba kedua API sebelum menyimpulkan fungsi game tidak ditemukan.
    local previous
    for index, api in ipairs({ (debug and debug.getconstants) or false, getconstants or false }) do
        if type(api) == "function" and api ~= previous then
            previous = api
            local ok, constants = pcall(api, fn)
            if ok and type(constants) == "table" and next(constants) ~= nil then
                Refs.ConstantsAPI = index == 1 and "debug.getconstants" or "getconstants"
                return constants
            end
        end
    end
    return {}
end
local getUpvalues -- dipakai juga oleh pencarian inventori sebelum bagian Auto Collect

-- Fungsi place game: satu-satunya yang memakai "placedAt" + "flips" sekaligus.
-- Kirimnya "tile" (game baru, ByteNet) atau "SetTile" (game lama).
local function isSetTileFn(fn)
    if not getconsts then return false end
    local ok, consts = pcall(getconsts, fn)
    if not ok or type(consts) ~= "table" then return false end
    local hasSend, hasPlaced, hasFlips = false, false, false
    for _, c in pairs(consts) do
        if c == "tile" or c == "SetTile" then hasSend = true
        elseif c == "placedAt" then hasPlaced = true
        elseif c == "flips" then hasFlips = true end
    end
    return hasSend and hasPlaced and hasFlips
end

-- Fungsi pukul game: teks "Empty the Vending Machine first!" + "newCrack"
-- (game lama: "HarvestProvider")
local function isPunchFn(fn)
    if not getconsts then return false end
    local ok, consts = pcall(getconsts, fn)
    if not ok or type(consts) ~= "table" then return false end
    local hasVend, hasMark = false, false
    for _, c in pairs(consts) do
        if type(c) == "string" then
            local text = c:lower()
            if text:find("vending", 1, true)
                and (text:find("empty", 1, true) or text:find("break", 1, true)) then
                hasVend = true
            end
            if c == "newCrack" or c == "HarvestProvider" then hasMark = true end
        end
    end
    return hasVend and hasMark
end

-- Fungsi game yang menggambar tangan karakter saat memukul / memasang
function Anim.isArmFn(fn)
    if not getconsts then return false end
    local ok, consts = pcall(getconsts, fn)
    if not ok or type(consts) ~= "table" then return false end
    local a, b, c = false, false, false
    for _, k in pairs(consts) do
        if k == "forearm" then a = true
        elseif k == "heldReach" then b = true
        elseif k == "punchReach" then c = true end
    end
    return a and b and c
end

-- Cari nomor upvalue "aksi terakhir" (tabel {t, x, y, facing} atau nil) di fungsi tangan.
-- Upvalue ini dipakai bersama oleh kode input & gambar karakter game, jadi cukup diganti sekali.
function Anim.bind(fn)
    local gu = (debug and debug.getupvalue) or getupvalue
    local su = (debug and debug.setupvalue) or setupvalue
    if not (gu and su) then return false end
    local vals, last = {}, 0
    for i = 1, 16 do
        local ok, v = pcall(gu, fn, i)
        if not ok then break end
        vals[i] = v
        if v ~= nil then last = i end
    end
    for i = 1, last - 1 do
        local v = vals[i]
        if v == nil or (type(v) == "table" and rawget(v, "t") ~= nil and rawget(v, "facing") ~= nil) then
            Anim.fn, Anim.idx, Anim.set = fn, i, su
            return true
        end
    end
    return false
end

local function isStateHolder(v)
    local fn = rawget(v, "state")
    if type(fn) ~= "function" then return false end
    local ok, s = pcall(fn)
    return ok and type(s) == "table" and type(s.x) == "number" and type(s.y) == "number"
        and s.facing ~= nil and s.vx ~= nil
end

-- Pastikan fungsi milik game, bukan milik script ini
local function isGameFn(fn)
    if fn == isSetTileFn or fn == isPunchFn then return false end
    if isexecutorclosure then
        local ok, res = pcall(isexecutorclosure, fn)
        if ok and res then return false end
    end
    -- Fungsi game juga bisa berada di Shared / PlayerScripts. Nama source bukan
    -- bukti bahwa fungsi itu bukan milik game; cocokkan sidik fungsi di bawah.
    return true
end

function Refs.member(v, key)
    local ok, value = pcall(function() return v[key] end)
    if ok then return value end
end

function Refs.inventorySlots(v)
    if type(v) ~= "table" then return nil end
    -- slots boleh diwariskan lewat __index, bukan hanya field mentah pada tabel.
    local slots = Refs.member(v, "slots")
    return type(slots) == "table" and slots or nil
end

-- require() dari executor tidak selalu memberi objek modul yang identik dengan
-- require() milik game. Terima kontrak inventori yang sama tanpa menyamakan closure.
function Refs.inventoryOK(v)
    if v == InventoryModule or not Refs.inventorySlots(v) then return false end
    local count = Refs.member(v, "count")
    if type(count) ~= "function" then return false end
    local ok, mt = pcall(getmetatable, v)
    if ok and type(mt) == "table" and (mt == InventoryModule or rawget(mt, "__index") == InventoryModule) then
        return true
    end
    if count == Refs.member(InventoryModule, "count") then return true end
    -- Jangan menerima tabel {slots = ...} saja (misalnya config atau daftar UI).
    return type(Refs.member(v, "add")) == "function"
        and type(Refs.member(v, "remove")) == "function"
        and type(Refs.member(v, "room")) == "function"
end

-- Telusuri referensi dengan batas ukuran/kedalaman, tanpa memanggil metode yang
-- mengubah isi tas. Ini juga bekerja ketika getgc() tidak mengekspos tabel game.
function Refs.findInventory(roots, limit)
    limit = limit or 1200
    local queue, seen, cursor = {}, {}, 1
    local found = Refs.inventoryOK(Refs.Inv) and Refs.Inv or nil
    local source = found and Refs.InvSource or nil
    local keys = { "inventory", "Inventory", "inv", "Inv", "backpack", "Backpack",
        "bag", "Bag", "data", "Data", "state", "State", "openBackpack", "ui" }
    local function push(value, depth, label)
        local kind = type(value)
        if (kind ~= "table" and kind ~= "function") or seen[value] or #queue >= limit then return end
        if value == G or value == _G or value == Refs or value == UI or value == Session
            or value == State or value == ItemDB or value == InventoryModule then return end
        if kind == "function" and not isGameFn(value) then return end
        seen[value] = true
        queue[#queue + 1] = { value = value, depth = depth, label = label }
    end
    for _, root in ipairs(roots) do push(root.value, 0, root.label) end
    while cursor <= #queue do
        local entry = queue[cursor]
        cursor = cursor + 1
        local value, depth = entry.value, entry.depth
        if type(value) == "table" then
            if not found and Refs.inventoryOK(value) then found, source = value, entry.label end
            if not Refs.World and type(rawget(value, "fg")) == "table"
                and type(rawget(value, "bg")) == "table" and type(rawget(value, "w")) == "number"
                and type(rawget(value, "h")) == "number" and rawget(value, "spawn") ~= nil then
                Refs.World = value
            end
            if found and Refs.World then return found, source, "objek " .. tostring(cursor - 1) end
            if depth < 5 then
                -- Field bernama didahulukan supaya objek UI besar tidak memenuhi antrian.
                for _, key in ipairs(keys) do
                    push(rawget(value, key), depth + 1, entry.label .. "." .. key)
                end
                local count = 0
                for key, child in next, value do
                    count = count + 1
                    if count > 64 then break end
                    -- Grid tile / isi slot bukan pemilik inventori dan bisa sangat besar.
                    if key ~= "_G" and key ~= "_ENV" and key ~= "fg" and key ~= "bg"
                        and key ~= "slots" and key ~= "live" and key ~= "free" then
                        push(child, depth + 1, entry.label)
                    end
                end
                local ok, mt = pcall(getmetatable, value)
                if ok and type(mt) == "table" then push(rawget(mt, "__index"), depth + 1, entry.label) end
            end
        elseif depth < 5 and getUpvalues then
            for _, upvalue in pairs(getUpvalues(value)) do
                push(upvalue, depth + 1, entry.label .. ".upvalue")
            end
        end
        if cursor % 25 == 0 then Session.Breathe() end
    end
    local canRead = (debug and (type(debug.getupvalues) == "function" or type(debug.getupvalue) == "function"))
        or type(getupvalues) == "function" or type(getupvalue) == "function"
    return found, source, "objek " .. tostring(cursor - 1) .. "; upvalue " .. (canRead and "tersedia" or "tidak tersedia")
end

function Refs.inventoryFn(fn)
    if not getconsts then return true end
    local ok, constants = pcall(getconsts, fn)
    if not ok or type(constants) ~= "table" then return false end
    for _, key in pairs(constants) do
        if key == "slots" or key == "inventory" or key == "Inventory"
            or key == "backpack" or key == "Backpack" or key == "openBackpack" then return true end
    end
    return false
end

function Refs.inventoryEntries()
    local inv = Refs.Inv
    local slots = Refs.inventorySlots(inv)
    if not Refs.inventoryOK(inv) or type(slots) ~= "table" then
        Refs.InvError = "Data inventori belum ditemukan (deteksi r2); tekan Hubungkan ke game"
        return {}
    end
    Refs.InvError = nil
    local out = {}
    -- pairs tetap membaca slot setelah lubang / indeks 0; ipairs berhenti di lubang pertama.
    for _, slot in pairs(slots) do
        if type(slot) == "table" then
            local id, n = tonumber(slot.id), tonumber(slot.n)
            if id and id >= 0 and id < math.huge and id % 1 == 0 and n and n > 0 and n < math.huge then
                out[#out + 1] = { id = id, n = n }
            end
        end
    end
    return out
end

local function findRefs()
    -- Periksa kemampuan scan sebelum menghapus hasil quickRefs yang sudah berhasil.
    if type(getgc) ~= "function" then
        Refs.ScanErr = "Executor tidak punya getgc()"
        return false, Refs.ScanErr
    end
    local okGC, objects = pcall(getgc, true)
    if not okGC or type(objects) ~= "table" then
        Refs.ScanErr = "Scan game gagal: " .. tostring(objects)
        return false, Refs.ScanErr
    end
    Refs.ScanErr = nil
    Refs.ConstantsAPI = nil
    local previousInv = Refs.inventoryOK(Refs.Inv) and Refs.Inv or nil
    local previousSource = Refs.InvSource
    local inventoryRoots = {}
    Refs.World, Refs.Inv, Refs.SetTile, Refs.State, Refs.Punch, Refs.Menu = nil, nil, nil, nil, nil, nil
    Refs.StateOwner = nil
    Refs.Input, Refs.InputSource = nil, nil
    Refs.InvSource = nil
    Refs.Gems = nil
    Refs.Hud = nil
    Refs.Others = nil
    Refs.Arm = nil
    Refs.Particles = {}
    Anim.Particles = nil
    for _, v in pairs(objects) do
        local tv = type(v)
        if tv == "table" then
            if not Refs.World then
                local ok, isWorld = pcall(function()
                    return type(rawget(v, "fg")) == "table" and type(rawget(v, "bg")) == "table"
                        and type(rawget(v, "w")) == "number" and type(rawget(v, "h")) == "number"
                        and rawget(v, "spawn") ~= nil
                end)
                if ok and isWorld then Refs.World = v end
            end
            if not Refs.Inv then
                if Refs.inventoryOK(v) then
                    Refs.Inv, Refs.InvSource = v, "getgc"
                elseif #inventoryRoots < 160 and (rawget(v, "inventory") or rawget(v, "Inventory")
                    or rawget(v, "inv") or rawget(v, "backpack")) then
                    inventoryRoots[#inventoryRoots + 1] = { value = v, label = "data game" }
                end
            end
            if not Refs.State then
                local ok, isHolder = pcall(isStateHolder, v)
                if ok and isHolder then Refs.State, Refs.StateOwner = rawget(v, "state"), v end
            end
            if not Refs.Menu then
                local ok, isMenu = pcall(function()
                    return type(Refs.member(v, "openBackpack")) == "function" and type(Refs.member(v, "ui")) == "table"
                end)
                if ok and isMenu then Refs.Menu = v end
            end
            if not Refs.Gems then
                local ok, isG = pcall(function() return type(rawget(v, "addGems")) == "function" end)
                if ok and isG then Refs.Gems = v end
            end
            if not Refs.Hud then
                local ok, isH = pcall(function()
                    return type(rawget(v, "punchRange")) == "function" and type(rawget(v, "handPower")) == "function"
                end)
                if ok and isH then Refs.Hud = v end
            end
            if not Refs.Others then
                -- data pemain lain: punya list(), where(), playerAt()
                local ok, isO = pcall(function()
                    return type(rawget(v, "list")) == "function" and type(rawget(v, "where")) == "function"
                        and type(rawget(v, "playerAt")) == "function"
                end)
                if ok and isO then Refs.Others = v end
            end
            if ParticlesOk then
                local ok, isP = pcall(function()
                    return getmetatable(v) == ParticlesModule and type(rawget(v, "live")) == "table"
                        and type(rawget(v, "free")) == "table"
                end)
                if ok and isP then table.insert(Refs.Particles, v) end
            end
        elseif tv == "function" and isGameFn(v) then
            if not Refs.SetTile and isSetTileFn(v) then
                Refs.SetTile = v
            elseif not Refs.Punch and isPunchFn(v) then
                Refs.Punch = v
            end
            if not Refs.Inv and #inventoryRoots < 160 and Refs.inventoryFn(v) then
                inventoryRoots[#inventoryRoots + 1] = { value = v, label = "fungsi game" }
            end
        end
        if Refs.World and Refs.Inv and Refs.SetTile and Refs.State and Refs.Punch
            and Refs.Menu and Refs.Gems and Refs.Hud and Refs.Others then break end
    end
    if not Refs.Inv then
        table.insert(inventoryRoots, 1, { value = Refs.World, label = "world" })
        table.insert(inventoryRoots, 1, { value = Refs.Menu, label = "menu" })
        table.insert(inventoryRoots, 1, { value = MenuModOk and MenuModule or nil, label = "WorldMenu" })
        Refs.Inv, Refs.InvSource, Refs.InvScanInfo = Refs.findInventory(inventoryRoots)
    end
    if not Refs.Inv and previousInv then Refs.Inv, Refs.InvSource = previousInv, previousSource end
    return Refs.World ~= nil
end

local function refsText()
    return "World: " .. (Refs.World and "OK" or "TIDAK")
        .. " | Inventori: " .. (Refs.inventoryOK(Refs.Inv) and "OK" or "TIDAK")
        .. " | setTile: " .. (Refs.SetTile and "OK" or "cadangan")
        .. " | Posisi: " .. (Refs.State and "OK" or "cadangan")
        .. " | Pukul: " .. (Refs.Punch and "OK" or "TIDAK")
        .. " | Drop: " .. (Drops.list and "OK" or "TIDAK")
        .. " | Pohon: " .. (Refs.Trees and "OK" or "TIDAK")
        .. " | Pemain: " .. (Refs.Others and "OK" or "TIDAK")
        .. " | Animasi: " .. (Anim.fn and "OK" or "TIDAK")
        .. " | Dropdown: " .. (UI.DropErr and ("ERROR " .. tostring(UI.DropErr))
            or (not Refs.inventoryOK(Refs.Inv) and "menunggu inventori") or (UI.DropOk and "OK" or "-"))
        .. "\nKontrol gerak: " .. tostring(AutoInput and AutoInput.status and AutoInput.status() or "belum diperiksa")
        .. "\nStartup: " .. tostring(Shared and Shared.Status or "-")
        .. "\nDeteksi inventori r2: " .. tostring(Refs.InvSource or Refs.InvScanInfo or "-")
        .. "\nPembaca fungsi game: " .. tostring(Refs.ConstantsAPI or "konstanta belum terbaca")
        .. (Refs.InvError and ("\nInventori: " .. Refs.InvError) or "")
        .. (Refs.InvWatchErr and ("\nEvent inventori: " .. Refs.InvWatchErr) or "")
        .. (Refs.ScanErr and ("\nScan: " .. Refs.ScanErr) or "")
end

---------------------------------------------------------------------
-- ITEM & INVENTORI
---------------------------------------------------------------------
local function itemName(id)
    local it = ItemDB[id]
    return (it and it.name) or ("Item #" .. tostring(id))
end

local function invCount(id)
    if not Refs.Inv then return 0 end
    local ok, n = pcall(function() return Refs.Inv:count(id) end)
    n = ok and tonumber(n) or nil
    if n and n >= 0 and n < math.huge then return n end
    local total = 0
    for _, slot in ipairs(Refs.inventoryEntries()) do
        if slot.id == tonumber(id) then total = total + slot.n end
    end
    return total
end

local function isPlaceable(id)
    local it = ItemDB[id]
    if not it then return false end
    if it.kind == "tool" or it.kind == "cloth" or it.kind == "clothes" or it.kind == "consumable" then
        return false
    end
    if it.lock or it.area then return false end
    return true
end

local function placeableIds()
    local ids, seen = {}, {}
    for _, slot in ipairs(Refs.inventoryEntries()) do
        if not seen[slot.id] and isPlaceable(slot.id) then
            seen[slot.id] = true
            ids[#ids + 1] = slot.id
        end
    end
    table.sort(ids)
    return ids
end

local function inventoryLabels(ids)
    local out = {}
    for _, id in ipairs(ids or placeableIds()) do
        out[#out + 1] = string.format("%s [%d]", itemName(id), id)
    end
    if #out == 0 then out = { "(inventori kosong / belum terbaca)" } end
    return out
end

-- Dropdown cuma di-refresh kalau jenis item berubah (biar tidak lag)
local lastInvSig = nil
local invRefreshPending = false

local lastSeedSig = nil
local lastBlockSig = nil

-- Seed di inventori (untuk Farmer)
local function seedIds()
    local ids, seen = {}, {}
    for _, slot in ipairs(Refs.inventoryEntries()) do
        local it = ItemDB[slot.id]
        if it and it.kind == "seed" and not seen[slot.id] then
            seen[slot.id] = true
            ids[#ids + 1] = slot.id
        end
    end
    table.sort(ids)
    return ids
end

-- Setelah daftar di-refresh, pilih lagi item yang sedang dipakai (dari config / pilihan lama)
local function selectSaved(dd, labels, id)
    if not dd or not id then return true end
    local want = "[" .. tostring(id) .. "]"
    for _, label in ipairs(labels) do
        if string.sub(label, -#want) == want then
            local ok, err = UI.exec(function() dd:Select(label) end)
            if not ok then UI.DropErr = "Pilih item: " .. tostring(err) end
            return ok
        end
    end
    return true
end

-- Refresh 1 dropdown; error dicatat (tampil di tab Koneksi)
function UI.ddRefresh(dd, labels)
    if not dd then return true end
    local ok, err = UI.exec(function() dd:Refresh(labels) end)
    if ok then
        UI.DropOk = os.clock()
    else
        UI.DropErr = ("%s (id %s/%s)"):format(tostring(err), tostring(UI.ident()), tostring(Session.Ident))
        UI.DropErrAt = os.clock()
    end
    return ok, err
end

local function doInvRefresh(force)
    UI.DropErr = nil
    if not Refs.inventoryOK(Refs.Inv) and (force or os.clock() >= (UI.NextInvLookup or 0)) then
        UI.NextInvLookup = os.clock() + 10
        if Anim.quickRefs then pcall(Anim.quickRefs) end
        if not Refs.inventoryOK(Refs.Inv) then findRefs() end
        if UI.watchInventory then UI.watchInventory() end
    end
    -- Vending memperbarui daftarnya saat tab dibuka. Perubahan jumlah item
    -- tidak boleh memicu scan seluruh world di setiap event inventori.
    local ids = placeableIds()
    local sig = table.concat(ids, ",")
    if force or sig ~= lastInvSig then
        local labels = inventoryLabels(ids)
        local ok = UI.ddRefresh(UI.InvDropdown, labels)
        if ok then ok = selectSaved(UI.InvDropdown, labels, State.SelectedId) end
        lastInvSig = ok and sig or nil
    end
    local sids = seedIds()
    local ssig = table.concat(sids, ",")
    if force or ssig ~= lastSeedSig then
        local labels = {}
        for _, id in ipairs(sids) do
            labels[#labels + 1] = string.format("%s [%d]", itemName(id), id)
        end
        if #labels == 0 then labels = { "(tidak ada seed di inventori)" } end
        local ok = UI.ddRefresh(UI.SeedDropdown, labels)
        if ok then ok = selectSaved(UI.SeedDropdown, labels, Farmer.SeedId) end
        if UI.PabrikSeedDropdown then
            local pok = UI.ddRefresh(UI.PabrikSeedDropdown, labels)
            if pok then pok = selectSaved(UI.PabrikSeedDropdown, labels, Pabrik.SeedId) end
            ok = ok and pok
        end
        lastSeedSig = ok and ssig or nil
    end
    -- item Auto Put (apa saja yang bisa dipasang di depan, bukan seed / background)
    local pids, hasSaved = {}, false
    for _, id in ipairs(ids) do
        local it = ItemDB[id]
        if it and it.kind ~= "seed" and not it.background then
            pids[#pids + 1] = id
            if id == Build.PutId then hasSaved = true end
        end
    end
    -- pilihan tetap ada walau stoknya sedang habis
    if Build.PutId and not hasSaved and ItemDB[Build.PutId] then pids[#pids + 1] = Build.PutId end
    local psig = table.concat(pids, ",")
    if force or psig ~= UI.LastPutSig then
        local labels = {}
        for _, id in ipairs(pids) do
            labels[#labels + 1] = string.format("%s [%d]", itemName(id), id)
        end
        if #labels == 0 then labels = { "(tidak ada item di inventori)" } end
        local ok = UI.ddRefresh(UI.PutDropdown, labels)
        if ok then ok = selectSaved(UI.PutDropdown, labels, Build.PutId) end
        UI.LastPutSig = ok and psig or nil
    end
    -- block padat untuk pijakan
    local bids = {}
    for _, id in ipairs(ids) do
        local it = ItemDB[id]
        if it and it.solid and it.kind ~= "seed" then bids[#bids + 1] = id end
    end
    local bsig = table.concat(bids, ",")
    if force or bsig ~= lastBlockSig then
        local labels = {}
        for _, id in ipairs(bids) do
            labels[#labels + 1] = string.format("%s [%d]", itemName(id), id)
        end
        if #labels == 0 then labels = { "(tidak ada block padat di inventori)" } end
        local ok = true
        for _, entry in ipairs({
            { dd = UI.ClearBlockDropdown, id = Clear.ScaffoldId },
            { dd = UI.FarmerBlockDropdown, id = Farmer.ScaffoldId },
            { dd = UI.BuildBlockDropdown, id = Build.BlockId },
        }) do
            local refreshed = UI.ddRefresh(entry.dd, labels)
            if refreshed then refreshed = selectSaved(entry.dd, labels, entry.id) end
            ok = ok and refreshed
        end
        lastBlockSig = ok and bsig or nil
    end
    -- daftar Splice & Tas (dibuat di bagian bawah script)
    if UI.SpliceRefresh then
        local ok, err = pcall(UI.SpliceRefresh, force)
        if not ok then UI.DropErr = "Splice: " .. tostring(err) end
    end
    if UI.TrashRefresh then
        local ok, err = pcall(UI.TrashRefresh, force)
        if not ok then UI.DropErr = "Tas: " .. tostring(err) end
    end
end

function UI.checkInventory(force, silent)
    if not alive() then return false, "Sesi script sudah ditutup" end
    if not force and not UI.menuOpen() then
        UI.InvDirty = true
        return true
    end
    if UI.InvBusy then
        UI.InvDirty = true
        UI.InvForce = UI.InvForce or force == true
        return true
    end
    UI.InvBusy, UI.InvDirty = true, false
    UI.InvLastAt = os.clock()
    local ok, err = pcall(doInvRefresh, force)
    UI.InvBusy = false
    if not alive() then return false, "Sesi script sudah ditutup" end
    if not ok then UI.DropErr = tostring(err) end
    if UI.RefInfo and UI.visible("Koneksi") then pcall(function() UI.RefInfo:SetDesc(refsText()) end) end
    local why = Refs.InvError or UI.DropErr
    if why then
        if force or why ~= UI.LastInvWarning or os.clock() >= (UI.NextInvWarning or 0) then
            UI.LastInvWarning, UI.NextInvWarning = why, os.clock() + 10
            warn("[Xoercy.net] inventori: " .. tostring(why))
        end
        if force and not silent then notify("Inventori", tostring(why), 6) end
    end
    return ok and why == nil, why
end

local function refreshInvDropdown(force)
    if not alive() then return end
    UI.InvDirty = true
    if force then UI.InvForce = true end
    if not force and not UI.menuOpen() then return end
    if not force and invRefreshPending then return end
    invRefreshPending = true
    UI.later("inv", function()
        invRefreshPending = false
        local f = UI.InvForce == true
        UI.InvForce = false
        if alive() then UI.checkInventory(f) end
    end, force and 0 or math.max(0.15, (UI.InvLastAt or -1) + 0.75 - os.clock()))
end

local invConn
local function watchInventory()
    if invConn then
        pcall(function() invConn:Disconnect() end)
        local index = table.find(Connections, invConn)
        if index then table.remove(Connections, index) end
    end
    invConn = nil
    Refs.InvWatchErr = nil
    if not Refs.Inv then return end
    local ok, err = pcall(function()
        local signal = Refs.Inv.changed
        if typeof(signal) == "Instance" then signal = signal.Event end
        if not signal or type(signal.Connect) ~= "function" then
            error("Event changed tidak tersedia; gunakan Refresh daftar")
        end
        invConn = signal:Connect(function()
            if alive() then refreshInvDropdown(false) end
        end)
    end)
    if ok and invConn then
        table.insert(Connections, invConn)
    elseif not ok then
        Refs.InvWatchErr = tostring(err)
    end
end
UI.watchInventory = watchInventory

---------------------------------------------------------------------
-- WORLD: tile & posisi karakter
---------------------------------------------------------------------
local function tileAt(layer, x, y)
    local w = Refs.World
    if not w or x < 0 or y < 0 or x >= w.w or y >= w.h then return nil end
    local grid = w[layer]
    local row = grid and grid[y]
    return row and (row[x] or 0) or nil
end

local function getView()
    local gg = PlayerGui:FindFirstChild("GameGui")
    local cam = gg and gg:FindFirstChild("World") and gg.World:FindFirstChild("Camera")
    local tiles = cam and cam:FindFirstChild("Tiles")
    local pv = cam and cam:FindFirstChild("PlayerView")
    if not (tiles and pv) then return nil end
    local sample = tiles:FindFirstChildWhichIsA("ImageLabel")
    if not sample or sample.AbsoluteSize.X <= 0 then return nil end
    return { tiles = tiles, pv = pv, ts = sample.AbsoluteSize.X }
end

local function getPlayerTile()
    if Refs.State then
        local ok, s = pcall(Refs.State)
        if ok and type(s) == "table" and type(s.x) == "number" then
            if s.active == false then return nil end
            return math.floor(s.x) + State.CalibX, math.floor(s.y - 0.475) + State.CalibY
        end
    end
    local v = getView()
    if not v then return nil end
    local center = v.pv.AbsolutePosition + v.pv.AbsoluteSize / 2
    local rel = center - v.tiles.AbsolutePosition
    return math.floor(rel.X / v.ts) + State.CalibX, math.floor(rel.Y / v.ts) + State.CalibY
end

-- Tile, block & mode Auto Farm yang dipakai sekarang (Pabrik memakai miliknya sendiri)
local function farmOffsets()
    local o = State.Override
    return (o and o.offsets) or State.Offsets
end
local function farmBlock()
    local o = State.Override
    if o then return o.block end
    return State.SelectedId
end
local function farmMode()
    local o = State.Override
    return (o and o.mode) or State.Mode
end

local function sortedOffsets()
    local list = {}
    for key in pairs(farmOffsets()) do
        local dx, dy = string.match(key, "^(-?%d+),(-?%d+)$")
        table.insert(list, { dx = tonumber(dx), dy = tonumber(dy) })
    end
    table.sort(list, function(a, b)
        if a.dy ~= b.dy then return a.dy < b.dy end
        return a.dx < b.dx
    end)
    return list
end

---------------------------------------------------------------------
-- AKSI DASAR: place & pukul
---------------------------------------------------------------------
local function sendSetTile(layer, x, y, id)
    if id ~= 0 and State.Visual and Anim.place then Anim.place(x, y, id) end
    if Refs.SetTile then
        local ok, result, reason = pcall(Refs.SetTile, layer, x, y, id, false, false)
        if ok and result == false then return false, reason or "fungsi place game menolak aksi" end
        if ok then return true end
        warn("[Xoercy.net] setTile game gagal, pakai remote langsung: " .. tostring(result))
    end
    if NetOk and type(Net) == "table" and type(Net.tile) == "table" then
        -- sama seperti game: layer 1 = fg, 2 = bg
        local ok = pcall(Net.tile.send, {
            layer = (layer == "bg") and 2 or 1, x = x, y = y, id = id, flip = false,
        })
        if not ok then return false end
    elseif SetTileRemote then
        SetTileRemote:FireServer(layer, x, y, id, false)
    else
        return false
    end
    local grid = Refs.World and Refs.World[layer]
    if grid and grid[y] then grid[y][x] = id end
    return true
end

local function sendHitFx(x, y)
    if NetOk and type(Net) == "table" and Net.act then
        pcall(Net.act.send, { x = x + 0.5, y = y + 0.5 })
    end
end

local function hitsNeeded(id)
    if State.HitsOverride > 0 then return State.HitsOverride end
    local it = ItemDB[id]
    if not it then return 4 end
    local h = (it.kind == "seed") and 20 or it.hits
    return tonumber(h) or 4
end

function Refs.protectedItem(id)
    local it = ItemDB[id]
    if not it then return false end
    if it.lock or it.area or it.guildLock or it.vend or it.display then return true end
    local kind = string.lower(tostring(it.kind or "")):gsub("[_%-%s]+", "")
    if kind == "lock" or kind == "worldlock" or kind == "arealock" or kind == "guildlock" then return true end
    local name = string.lower(tostring(it.name or "")):gsub("<.->", ""):gsub("`.", ""):gsub("[_%-%s]+", " ")
    if name:find("%f[%a]lock%f[%A]") then return true end
    local compact = name:gsub("%s", "")
    return compact == "worldlock" or compact == "diamondlock" or compact == "bluegemlock"
        or compact == "guildlock" or compact == "smalllock" or compact == "biglock"
        or compact == "hugelock" or compact == "builderslock"
end

local function canBreak(id)
    if not id or id == 0 or Refs.protectedItem(id) then return false end
    local it = ItemDB[id]
    if not it then return false end
    local h = (it.kind == "seed") and 20 or it.hits
    return h == nil or h > 0
end

-- Game abaikan pukulan ke tile yang baru di-place (< 0.3 detik)
local PLACE_GUARD = 0.32

-- Place 1 tile kalau kosong. Hasil: "place" / "habis" / nil
local function tryPlace(x, y)
    local sel = farmBlock()
    if not sel then return nil end
    local fg = tileAt("fg", x, y)
    if fg == nil then return nil end
    local bg = tileAt("bg", x, y)
    local it = ItemDB[sel]
    local layer = (it and it.background) and "bg" or "fg"
    local cur = (layer == "bg") and bg or fg
    if not (cur == 0 and (layer == "bg" or fg == 0)) then return nil end
    if invCount(sel) <= 0 then return "habis" end

    local sent, reason = sendSetTile(layer, x, y, sel)
    if not sent then
        State.LastAction = "Place gagal: " .. tostring(reason or "fungsi place / pengiriman tidak tersedia")
        return nil, "place-error"
    end
    if Refs.Inv then pcall(function() Refs.Inv:remove(sel, 1) end) end
    local key = x .. "," .. y
    HitCount[key] = nil
    PlacedAt[key] = os.clock()
    State.Placed += 1
    State.LastAction = "Place " .. itemName(sel) .. " (" .. x .. "," .. y .. ")"
    return "place"
end

-- Masih ada yang bisa dipecah di tile ini? (block depan / background)
local function breakableAt(x, y)
    local fg = tileAt("fg", x, y)
    if fg == nil then return false end
    if fg ~= 0 then return canBreak(fg) end
    local bg = tileAt("bg", x, y)
    return State.BreakBackground and bg ~= nil and bg ~= 0 and canBreak(bg)
end

-- Pukul 1 kali. Hasil: "hit" / "broke" / nil
-- includeBg = ikut pecah background
local function tryBreak(x, y, includeBg, nativeOnly, settle, live)
    if live and not live() then return nil, "cancelled" end
    if includeBg == nil then includeBg = State.BreakBackground end
    local world, grid = Refs.World, Refs.World and Refs.World.fg
    local key = x .. "," .. y
    local fg = tileAt("fg", x, y)
    if fg == nil then return nil end
    local bg = tileAt("bg", x, y)
    local layer, id
    if fg ~= 0 then
        layer, id = "fg", fg
    elseif includeBg and bg ~= 0 then
        layer, id = "bg", bg
    end
    if not layer or not canBreak(id) then return nil end
    local spawn = world and world.spawn
    if spawn and x == spawn.X and y == spawn.Y then return nil, "protected" end

    -- tunggu sebentar kalau tile baru di-place
    local t = PlacedAt[key]
    if t then
        local age = os.clock() - t
        if age < PLACE_GUARD then task.wait(PLACE_GUARD - age) end
        PlacedAt[key] = nil
    end

    if Refs.World ~= world or not world or world.fg ~= grid then return nil, "world-changed" end
    if live and not live() then return nil, "cancelled" end
    -- Clear harus memilih ulang kalau isi tile berubah saat menunggu pijakan.
    if nativeOnly and (tileAt("fg", x, y) ~= fg or tileAt(layer, x, y) ~= id) then
        return nil, "tile-changed"
    end

    if type(Refs.Punch) == "function" then
        local ok, result, reason = pcall(Refs.Punch, x, y, State.MutePunch or nil, nil)
        if not ok then
            State.LastAction = ("Error pukul (%d,%d): %s"):format(x, y, tostring(result))
            return nil, "punch-error"
        end
        if settle and tileAt(layer, x, y) == id then
            local untilAt = os.clock() + settle
            while alive() and Refs.World == world and world.fg == grid
                and (not live or live())
                and tileAt(layer, x, y) == id and os.clock() < untilAt do task.wait(0.02) end
        end
        if Refs.World ~= world or world.fg ~= grid then return nil, "world-changed" end
        if live and not live() then return nil, "cancelled" end
        if tileAt(layer, x, y) ~= id then
            if State.Visual then Anim.swing(x, y, "punch") end
            Drops.brokeAt[key] = os.clock()
            State.Broken += 1
            State.LastAction = "Break " .. itemName(id) .. " (" .. x .. "," .. y .. ")"
            return "broke"
        end
        if result == false then
            State.LastAction = ("Pukul ditolak (%d,%d): %s"):format(x, y,
                tostring(reason or "fungsi game mengembalikan false"))
            return nil, "punch-rejected"
        end
        if State.Visual then Anim.swing(x, y, "punch") end
        State.LastAction = "Pukul " .. itemName(id) .. " (" .. x .. "," .. y .. ")"
        return "hit"
    end

    if nativeOnly then
        State.LastAction = "Fungsi pukul game terputus"
        return nil, "native-missing"
    end

    -- Cadangan: hitung pukulan sendiri
    local hc = HitCount[key]
    if not hc or hc.id ~= id or hc.layer ~= layer then
        hc = { id = id, layer = layer, n = 0 }
        HitCount[key] = hc
    end
    hc.n += 1
    sendHitFx(x, y)
    if State.Visual then Anim.swing(x, y, "punch") end
    local need = hitsNeeded(id)
    if hc.n >= need then
        sendSetTile(layer, x, y, 0)
        HitCount[key] = nil
        Drops.brokeAt[key] = os.clock()
        State.Broken += 1
        State.LastAction = "Break " .. itemName(id) .. " (" .. x .. "," .. y .. ")"
        return "broke"
    end
    State.LastAction = "Pukul " .. itemName(id) .. " " .. hc.n .. "/" .. need
    return "hit"
end

---------------------------------------------------------------------
-- AUTO COLLECT
---------------------------------------------------------------------
-- Cara game: World.takeDrop(uid, jumlah) -> server balas jumlahnya -> masuk inventori.
-- Game cuma ambil drop yang disentuh badan; di sini drop diambil langsung.
local TakeDropRemote = WorldRemotes:FindFirstChild("TakeDrop") -- game lama saja

-- Fungsi tangan game dipanggil dari fungsi gambar yang terhubung ke RenderStepped:
-- cukup periksa upvalue fungsi-fungsi itu (jauh lebih ringan dari scan getgc).
function Anim.findFast()
    if not getconnections or Anim.fn then return Anim.fn ~= nil end
    for _, name in ipairs({ "RenderStepped", "Heartbeat", "PreRender", "Stepped" }) do
        local okS, sig = pcall(function() return RunService[name] end)
        if okS and sig then
            local ok, conns = pcall(getconnections, sig)
            if ok and type(conns) == "table" then
                for _, c in ipairs(conns) do
                    local okf, fn = pcall(function() return c.Function end)
                    if okf and type(fn) == "function" then
                        for _, u in pairs(getUpvalues(fn)) do
                            if type(u) == "function" and Anim.isArmFn(u) then
                                Refs.Arm = u
                                return Anim.bind(u)
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

-- Cari data world & isi tas dari WorldMenu dan callback gambar/input game.
-- Telusuri juga tabel di dalam upvalue; maks 800 objek, tanpa getgc.
function Anim.quickRefs()
    if Refs.inventoryOK(Refs.Inv) and Refs.World then return true end
    local roots = {
        { value = MenuModOk and MenuModule or nil, label = "WorldMenu" },
        { value = Refs.Menu, label = "menu" },
        { value = Refs.World, label = "world" },
    }
    if type(getconnections) == "function" then
        for _, service in ipairs({
            { object = RunService, names = { "RenderStepped", "Heartbeat", "PreRender", "Stepped" } },
            { object = UserInputService, names = { "InputBegan", "InputEnded" } },
        }) do
            for _, name in ipairs(service.names) do
                local okS, sig = pcall(function() return service.object[name] end)
                if okS and sig then
                    local ok, conns = pcall(getconnections, sig)
                    if ok and type(conns) == "table" then
                        for _, c in ipairs(conns) do
                            local okf, fn = pcall(function() return c.Function end)
                            if okf and type(fn) == "function" then
                                roots[#roots + 1] = { value = fn, label = name }
                            end
                            if #roots >= 100 then break end
                        end
                    end
                end
            end
        end
    end
    local inv, source, info = Refs.findInventory(roots, 800)
    Refs.Inv, Refs.InvSource, Refs.InvScanInfo = inv, source, info
    return Refs.inventoryOK(Refs.Inv)
end

function getUpvalues(fn)
    local all = (debug and debug.getupvalues) or getupvalues
    if type(all) == "function" then
        local ok, ups = pcall(all, fn)
        if ok and type(ups) == "table" then return ups end
    end
    local out = {}
    local gu = (debug and debug.getupvalue) or getupvalue
    if type(gu) == "function" then
        for i = 1, 60 do
            local result = table.pack(pcall(gu, fn, i))
            if not result[1] or result.n < 2 then break end
            -- Executor: value. Lua-compatible API: name, value (termasuk value nil).
            if result.n >= 3 and type(result[2]) == "string" then out[i] = result[3]
            else out[i] = result[2] end
        end
    end
    return out
end

function Drops.record(d)
    if type(d) ~= "table" then return false end
    local uidType = type(d.uid)
    if uidType ~= "number" and uidType ~= "string" then return false end
    if (uidType == "number" and (d.uid ~= d.uid or math.abs(d.uid) == math.huge))
        or (uidType == "string" and d.uid == "") then return false end
    for _, key in ipairs({ "id", "x", "y", "n" }) do
        local value = d[key]
        if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then return false end
    end
    return d.n >= 0 and d.id >= 0 and d.id % 1 == 0
end

-- World-scoped drop state. A new world/grid must not reuse old UIDs or requests.
function Drops.bindWorld()
    local w = Refs.World
    local grid = w and w.fg
    if Drops.World and (Drops.World ~= w or Drops.Grid ~= grid) then
        Drops.list, Drops.update, Drops.seen, Drops.TouchBalances, Drops.Pool = nil, nil, nil, nil, nil
        Drops.Source, Drops.nextTick = nil, nil
        Drops.brokeAt = {}
        table.clear(DropFailUntil)
    end
    Drops.World, Drops.Grid = w, grid
    return w
end

function Drops.pool()
    local w = Drops.bindWorld()
    if not Drops.Pool then Drops.Pool = { world = w, busy = 0, room = {} } end
    return Drops.Pool
end

function Drops.room(id)
    if id == 112 then return math.huge end
    local inv = Refs.Inv
    if inv and type(inv.room) == "function" then
        local ok, n = pcall(inv.room, inv, id)
        if ok and type(n) == "number" and n == n then return math.max(0, n) end
    end
    return nil
end

function Drops.balance(id)
    if id == 112 then
        if type(Stats.gemsNow) == "function" then
            local ok, n = pcall(Stats.gemsNow)
            if ok and type(n) == "number" then return n end
        end
        return nil
    end
    if not Refs.Inv then return nil end
    local ok, n = pcall(invCount, id)
    if ok and type(n) == "number" then return n end
    return nil
end

-- A disappearing drop is not sufficient evidence of a native pickup. Count
-- only the portion also confirmed by a positive inventory/gem balance change.
function Drops.observeTouches(seen)
    local previous, balances = Drops.seen or {}, Drops.TouchBalances or {}
    local ids, lost, current = {}, {}, {}
    for _, d in ipairs(Drops.snapshot()) do current[d.uid] = d end
    for d, n in pairs(previous) do
        ids[d.id] = true
        local now = current[d.uid]
        local left = now and now.id == d.id and now.n or 0
        lost[d.id] = (lost[d.id] or 0) + math.max(0, n - left)
    end
    for d in pairs(seen) do ids[d.id] = true end
    for id in pairs(ids) do
        local n = Drops.balance(id)
        local before = balances[id]
        if n and before then
            local got = math.min(lost[id] or 0, math.max(0, n - before))
            if got > 0 then
                State.Collected = State.Collected + got
                Stats.Items[id] = (Stats.Items[id] or 0) + got
            end
        end
        balances[id] = n
    end
    Drops.TouchBalances, Drops.seen = balances, seen
end

-- Item yang tidak pernah diambil / diurus script (1360 = Winter Gift)
Drops.Ignore = { [1360] = true }

function Drops.snapshot(list)
    local out = {}
    list = list or Drops.list
    if type(list) == "table" then
        for _, d in pairs(list) do
            if Drops.record(d) and not Drops.Ignore[tonumber(d.id)] then out[#out + 1] = d end
        end
    end
    return out
end

function Drops.key(list, drop)
    for key, value in pairs(list or {}) do
        if rawequal(value, drop) then return key end
    end
end

function Drops.fail(message)
    Drops.Status, Drops.LastError = message, message
end

-- Tabel kosong hanya sah dari getter drop milik world. Upvalue kosong bisa saja
-- cache lain: dahulu tabel itu diterima lebih dulu dan collect tidak melihat drop.
local function isDropList(t, allowEmpty)
    if type(t) ~= "table" or t == Refs.World or t == Refs.Inv then return false end
    if next(t) == nil then return allowEmpty == true end
    for _, d in pairs(t) do
        if Drops.record(d) then return true end
    end
    return false
end

-- deep = true: boleh pakai getgc (berat, bisa bikin lag / crash di HP) -> hanya dari tombol "Hubungkan ke game"
local function findDropRefs(deep)
    Drops.bindWorld()
    -- 0) fungsi game World.dropList(): daftar drop yang sama untuk semua world (paling ringan)
    local w0 = Refs.World
    local dl = w0 and rawget(w0, "dropList")
    if type(dl) == "function" then
        local okl, l = pcall(dl)
        if okl and isDropList(l, true) then
            if Drops.list ~= l then Drops.update = nil end
            Drops.list = l
            Drops.Source = "World.dropList"
            -- v5.9.0: fungsi update (kurangi / hapus drop) juga wajib dicari. Dulu langsung
            -- return di sini, jadi Drops.update kosong -> drop hasil mode Remote tidak dihapus.
            if not Drops.update then Drops.findUpdate() end
            return true
        end
    end
    if Drops.list and not deep then return true end -- yang lama masih dipakai
    Drops.list, Drops.update, Drops.Source = nil, nil, nil
    -- 1) dari fungsi World.dropTaken (isinya: daftar drop + fungsi update)
    local wd = Refs.World and rawget(Refs.World, "dropTaken")
    if type(wd) == "function" then
        for _, u in pairs(getUpvalues(wd)) do
            if not Drops.list and isDropList(u) then
                Drops.list = u
                Drops.Source = "World.dropTaken"
            end
        end
    end
    -- 2) dari handler DropTaken game
    local ev = WorldRemotes:FindFirstChild("DropTaken")
    if not Drops.list and ev and getconnections then
        local ok, conns = pcall(getconnections, ev.OnClientEvent)
        if ok and type(conns) == "table" then
            for _, c in ipairs(conns) do
                local okf, fn = pcall(function() return c.Function end)
                if okf and type(fn) == "function" then
                    for _, u in pairs(getUpvalues(fn)) do
                        if not Drops.list and isDropList(u) then
                            Drops.list = u
                            Drops.Source = "DropTaken event"
                        end
                    end
                end
                if Drops.list then break end
            end
        end
    end
    -- 3) cadangan: cari lewat getgc (hanya kalau diminta: berat)
    if not Drops.list and deep and type(getgc) == "function" then
        local ok, objects = pcall(getgc, true)
        if ok and type(objects) == "table" then
            for _, v in pairs(objects) do
                if isDropList(v) then Drops.list, Drops.Source = v, "getgc"; break end
            end
        end
    end
    if Drops.list then Drops.findUpdate() end
    return Drops.list ~= nil
end

-- Cari fungsi game yang mengurangi / menghapus drop (dipakai World.dropTaken).
-- Ciri: upvalue World.dropTaken, dan fungsi itu sendiri memegang daftar drop yang sama.
function Drops.findUpdate()
    local w, list = Refs.World, Drops.list
    local wd = w and rawget(w, "dropTaken")
    if type(wd) ~= "function" or not list then return false end
    for _, u in pairs(getUpvalues(wd)) do
        if type(u) == "function" then
            for _, uu in pairs(getUpvalues(u)) do
                if rawequal(uu, list) then
                    Drops.update = u
                    return true
                end
            end
        end
    end
    return false
end

-- Terapkan hasil ambil drop ke tampilan, sama seperti game:
--   sisa > 0 -> angka drop dikurangi; sisa 0 -> keluar dari daftar + frame dihapus.
-- Tanpa ini, loop gambar game menampilkan drop lagi (flown di-reset saat badan tidak menyentuh).
function Drops.applyTaken(d, left)
    local list = Drops.list
    if not list or Drops.key(list, d) == nil then return end
    if not Drops.update then Drops.findUpdate() end
    if Drops.update then
        local ok = pcall(Drops.update, d, left)
        if ok then
            if left > 0 then
                d.flown = nil
                if typeof(d.frame) == "Instance" then pcall(function() d.frame.Visible = not d.culled end) end
            end
            return
        end
    end
    -- cadangan manual (fungsi game tidak ketemu)
    d.n = left
    if left > 0 then
        pcall(function()
            if d.setGem then d.setGem(left) elseif d.count then d.count:set(left > 1 and tostring(left) or "") end
        end)
        d.flown = nil
        if typeof(d.frame) == "Instance" then pcall(function() d.frame.Visible = not d.culled end) end
    else
        local i = Drops.key(list, d)
        if type(i) == "number" and i >= 1 and i % 1 == 0 and i <= #list then table.remove(list, i)
        elseif i ~= nil then list[i] = nil end
        if typeof(d.frame) == "Instance" then pcall(function() d.frame:Destroy() end) end
    end
end

local function takeDrop(d)
    if not Drops.record(d) then return false end
    local pool = Drops.pool()
    local world, inventory, grid = Refs.World, Refs.Inv, Refs.World and Refs.World.fg
    if pool.busy >= 4 then return false end
    local worldTake = Refs.World and rawget(Refs.World, "takeDrop")
    if type(worldTake) ~= "function" and not TakeDropRemote then
        Drops.fail("Fungsi ambil drop game belum ditemukan; tekan Hubungkan ke game")
        return false
    end
    if not Drops.list or Drops.key(Drops.list, d) == nil then return false end
    if d.taking or d.pending or d.display or (d.n or 0) <= 0 then return false end
    -- drop yang kamu buang sendiri belum boleh dipungut lagi (aturan game), kecuali gems
    if d.armed == false and d.id ~= 112 then return false end
    local now = os.clock()
    if DropFailUntil[d.uid] and now < DropFailUntil[d.uid] then return false end

    local amount = d.n
    if d.id ~= 112 and Refs.Inv then -- 112 = gems, tidak makan slot
        local okr, room = pcall(function() return Refs.Inv:room(d.id) end)
        if okr and type(room) == "number" then amount = math.min(amount, math.max(0, room - (pool.room[d.id] or 0))) end
    end
    if amount <= 0 then -- inventori penuh: coba lagi 1 detik lagi
        Drops.fail("Inventori penuh untuk " .. itemName(d.id))
        DropFailUntil[d.uid] = now + 1
        local last = Hook.LastFull[d.id]
        if not last or now - last > 120 then
            Hook.LastFull[d.id] = now
            Hook.send("full", "Inventori penuh: " .. itemName(d.id) .. " tidak bisa diambil lagi")
        end
        return false
    end

    pool.busy = pool.busy + 1
    if d.id ~= 112 then pool.room[d.id] = (pool.room[d.id] or 0) + amount end
    d.taking = true -- cegah diambil dobel
    -- langsung hilang dari layar selama menunggu jawaban server.
    -- Tidak pakai d.flown: loop gambar game me-reset flown + memunculkan drop lagi
    -- tiap frame kalau badan tidak menyentuhnya (mode Remote = ambil dari jauh).
    if typeof(d.frame) == "Instance" then pcall(function() d.frame.Visible = false end) end
    local ok, taken
    if type(worldTake) == "function" then
        ok, taken = pcall(worldTake, d.uid, amount) -- cara game baru
    else
        ok, taken = pcall(TakeDropRemote.InvokeServer, TakeDropRemote, d.uid, amount)
    end
    d.taking = false
    pool.busy = math.max(0, pool.busy - 1)
    if d.id ~= 112 then pool.room[d.id] = math.max(0, (pool.room[d.id] or 0) - amount) end
    if Refs.World ~= world or Refs.Inv ~= inventory or not world or world.fg ~= grid then return false end

    if not (ok and type(taken) == "number" and taken > 0 and taken <= amount) then
        State.CollectFail = State.CollectFail + 1
        Drops.fail(ok and "Pengambilan drop ditolak / belum dikonfirmasi server"
            or ("Gagal ambil drop: " .. string.sub(tostring(taken), 1, 180)))
        d.refused = os.clock() -- tanda ditolak, sama seperti game
        d.failN = (d.failN or 0) + 1
        DropFailUntil[d.uid] = os.clock() + math.min(8, d.failN) -- 1, 2, 3.. detik (yang terus ditolak makin jarang)
        d.flown = nil
        if typeof(d.frame) == "Instance" then pcall(function() d.frame.Visible = not d.culled end) end
        return false
    end
    DropFailUntil[d.uid] = nil

    if d.id == 112 then
        if Refs.Gems then pcall(Refs.Gems.addGems, taken) end
    elseif Refs.Inv then
        pcall(function() Refs.Inv:add(d.id, taken) end)
    end
    Drops.applyTaken(d, math.max(0, (d.n or 0) - taken)) -- kurangi / hapus drop seperti game
    State.Collected = State.Collected + taken
    Stats.Items[d.id] = (Stats.Items[d.id] or 0) + taken
    State.LastAction = "Collect " .. itemName(d.id) .. " x" .. taken
    Drops.Status = "Terambil " .. itemName(d.id) .. " x" .. taken
    Drops.LastError = nil
    return true
end

local function inTile(t, x, y)
    return x >= t.x - 0.15 and x < t.x + 1.15 and y >= t.y - 0.15 and y < t.y + 1.15
end

-- ---------- Collector cepat ----------
-- Cek daftar drop TIAP FRAME. Drop di area langsung diambil, semuanya sekaligus
-- (paralel), jadi tidak antri menunggu balasan server satu per satu.
--   Auto Farm  : drop di tile yang dipilih di Grid
--   Clear / Farmer : drop di sekitar karakter
local OffsetParse = {}
local nextDropScan = 0

local function canTry(d, now)
    if not Drops.record(d) or d.taking or d.pending or d.display or d.n <= 0 then return false end
    if d.armed == false and d.id ~= 112 then return false end
    local fail = DropFailUntil[d.uid]
    return not (fail and now < fail)
end

-- Drop TIDAK diambil lewat remote oleh script: drop terambil oleh game sendiri saat badan
-- menyentuhnya (fisika game, seperti main manual). Di sini cuma cari daftar drop & hitung
-- drop yang terambil di dekat badan (untuk status).
-- Mode Remote (cara lama): drop di tile grid / di sekitar karakter diambil lewat fungsi ambil-drop game
function Drops.remoteTick(list, s)
    local world = Refs.World
    local offs = farmOffsets()
    local farmArea = (State.AutoCollect or State.Override ~= nil) and next(offs) ~= nil
    local nearArea = State.CollectAround or (Clear.Running and Clear.Collect) or (Farmer.Running and Farmer.Collect)
        or Pabrik.Running or Build.Running or Splice.Roaming
    if not farmArea and not nearArea then
        Drops.Status = "Pilih tile Grid atau aktifkan Collect di sekitar karakter"
        return 0
    end
    local cx, cy = s.x, s.y - 0.475
    local ptx, pty = getPlayerTile()
    local now = os.clock()
    local R = (State.CollectRadius or 3) + 0.2
    local z = Pabrik.Zone -- tempat drop pabrik tidak ikut diambil lagi
    if z and z.world ~= (Refs.World and rawget(Refs.World, "name")) then z = nil end
    local queued = 0
    -- Snapshot mencegah drop terlewati saat request cepat menghapus elemen list.
    for _, d in ipairs(Drops.snapshot(list)) do
        if Refs.World ~= world or not alive() or Drops.pool().busy >= 4 then break end
        if canTry(d, now) and not (z and math.abs(d.x - z.x) <= 2.5 and math.abs(d.y - z.y) <= 2.5) then
            local hit = nearArea and math.abs(d.x - cx) <= R and math.abs(d.y - cy) <= R
            if not hit and farmArea and ptx then
                for key in pairs(offs) do
                    local o = OffsetParse[key]
                    if not o then
                        local dx, dy = string.match(key, "^(-?%d+),(-?%d+)$")
                        o = { tonumber(dx), tonumber(dy) }
                        OffsetParse[key] = o
                    end
                    if o[1] and math.abs(math.floor(d.x) - (ptx + o[1])) <= 1
                        and math.abs(math.floor(d.y) - (pty + o[2])) <= 1 then
                        hit = true
                        break
                    end
                end
            end
            if hit and math.abs(d.x - cx) <= R and math.abs(d.y - cy) <= R then queued = queued + 1; task.spawn(takeDrop, d) end
        end
    end
    if queued == 0 then Drops.Status = "Menunggu drop dalam area collect" end
    return queued
end

local function collectTick()
    Drops.bindWorld()
    if State.DropPause or Pabrik.Traveling then
        Drops.seen, Drops.TouchBalances = nil, nil
        Drops.Status = "Collect dijeda saat mengantar drop"
        return
    end
    local busy = State.AutoCollect or State.CollectAround or State.Override ~= nil or (Clear.Running and Clear.Collect)
        or (Farmer.Running and Farmer.Collect) or Pabrik.Running or Build.Running or Build.Clearing or Splice.Roaming or Vend.Running
    if not busy then Drops.Status = "Mati"; return end
    local tnow = os.clock()
    if tnow < (Drops.nextTick or 0) then return end -- 5-10x per detik cukup (hemat FPS)
    Drops.nextTick = tnow + ((State.CollectMode == "Remote") and 0.1 or 0.2)
    local list = Drops.list
    if not list then
        Drops.Status = "Daftar drop belum ditemukan; coba Hubungkan ke game saat ada drop"
        local now = os.clock()
        if now >= nextDropScan then -- cari daftar drop paling sering tiap 5 detik
            nextDropScan = now + 5
            findDropRefs()
        end
        return
    end
    local ok, s = false, nil
    if Refs.State then ok, s = pcall(Refs.State) end
    if not (ok and type(s) == "table" and type(s.x) == "number" and type(s.y) == "number") then
        Drops.Status = "Posisi karakter belum terbaca"
        return
    end
    if State.CollectMode == "Remote" then
        Drops.seen, Drops.TouchBalances = nil, nil
        Drops.remoteTick(list, s) -- jumlah terambil dihitung oleh takeDrop
        return
    end
    Drops.Status = AutoInput.Menu and "Sentuhan: drop diambil saat badan menyentuhnya"
        or "Kontrol gerak game belum terhubung; tekan Hubungkan ke game"
    if State.CollectAround then Drops.Status = Drops.Status .. "; untuk radius gunakan mode Remote" end
    local cx, cy = s.x, s.y - 0.475
    local seen = {}
    for _, d in ipairs(Drops.snapshot(list)) do
        if type(d) == "table" and type(d.x) == "number" and math.abs(d.x - cx) <= 1.5 and math.abs(d.y - cy) <= 1.5 then
            seen[d] = d.n or 0
        end
    end
    Drops.observeTouches(seen)
end

-- Satu worker berurutan: pencarian yang yield tidak menumpuk pada Heartbeat.
task.spawn(function()
    while alive() do
        local ok, err = pcall(collectTick)
        if not ok then Drops.fail("Error collect: " .. string.sub(tostring(err), 1, 180)) end
        task.wait(State.CollectMode == "Remote" and 0.1 or 0.2)
    end
end)

-- Tunggu sebentar sampai drop di tile ini terambil (supaya tidak tertimpa block baru)
local function waitTileDrops(t, maxSec)
    local world = Refs.World
    if not Drops.list then return false end
    local deadline = os.clock() + maxSec
    repeat
        if not alive() or Refs.World ~= world then return false end
        local busy = false
        for _, d in ipairs(Drops.snapshot()) do
            if d.n > 0 and not d.display and inTile(t, d.x, d.y) then busy = true; break end
        end
        if not busy then return true end
        task.wait()
    until os.clock() >= deadline
    return false
end

-- Tunggu sampai drop yang menempel badan selesai dipungut game (sentuhan, bukan remote)
local function waitNearDrops(maxSec)
    local list = Drops.list
    if not list then return end
    task.wait(0.15) -- drop baru muncul sedikit terlambat
    local t0 = os.clock()
    while os.clock() - t0 < maxSec and alive() do
        local ok, s = false, nil
        if Refs.State then ok, s = pcall(Refs.State) end
        if not (ok and type(s) == "table" and type(s.x) == "number") then return end
        local cx, cy = s.x, s.y - 0.475
        local busy = false
        for _, d in ipairs(Drops.snapshot(list)) do
            -- sama dengan aturan game: < 0.6 tile mendatar & setinggi badan (kaki s.y, kepala s.y - 0.95)
            if type(d) == "table" and type(d.x) == "number" and (d.n or 0) > 0 and d.armed ~= false
                and math.abs(d.x - s.x) < 0.6 and d.y + 0.3 > s.y - 0.95 and d.y - 0.3 < s.y then
                local room = true
                if d.id ~= 112 and Refs.Inv then -- inventori penuh: tidak akan terpungut
                    local okr, r = pcall(function() return Refs.Inv:room(d.id) end)
                    if okr and type(r) == "number" and r <= 0 then room = false end
                end
                if room then
                    busy = true
                    break
                end
            end
        end
        if not busy then return end
        task.wait()
    end
end

---------------------------------------------------------------------
-- STATUS
---------------------------------------------------------------------
local function offsetsText()
    local list = {}
    for _, o in ipairs(sortedOffsets()) do
        table.insert(list, "(" .. o.dx .. "," .. o.dy .. ")")
    end
    return #list > 0 and table.concat(list, " ") or "-"
end

local lastStatusText = nil

local function updateStatus()
    if not UI.Status or not UI.visible("Farm") then return end
    local px, py = getPlayerTile()
    local sel = State.SelectedId
    local txt = "Status   : " .. (State.Running and "JALAN" or "BERHENTI")
        .. "\nBlock    : " .. (sel and (itemName(sel) .. " x" .. invCount(sel)) or "-")
        .. "\nKarakter : " .. (px and ("(" .. px .. "," .. py .. ")") or "tidak di world")
        .. "\nTile     : " .. offsetsText()
        .. "\nPlace/Break/Collect : " .. State.Placed .. " / " .. State.Broken .. " / " .. State.Collected
        .. (State.CollectFail > 0 and (" (ditolak " .. State.CollectFail .. ")") or "")
        .. "\nCollect r3 [" .. tostring(State.CollectMode) .. "]: " .. tostring(Drops.Status or "menunggu koneksi")
        .. "\nDaftar drop: " .. tostring(#Drops.snapshot()) .. " | sumber: " .. tostring(Drops.Source or "belum ditemukan")
        .. (Drops.LastError and ("\nAlasan collect: " .. Drops.LastError) or "")
        .. (State.Dropped > 0 and ("\nDrop seed: di-drop " .. State.Dropped) or "")
        .. "\nAksi     : " .. State.LastAction
        .. (State.FarmError and State.FarmError ~= State.LastAction
            and ("\nAlasan berhenti: " .. State.FarmError) or "")
        .. (State.WorkReason and ("\nCollect sebelum break: " .. State.WorkReason) or "")
        .. (State.DropError and ("\nDrop seed: " .. State.DropError) or "")
    if txt == lastStatusText then return end
    lastStatusText = txt
    task.defer(function()
        pcall(function() UI.Status:SetDesc(txt) end)
    end)
end

---------------------------------------------------------------------
-- MODE LITE (matikan particle + suara)
---------------------------------------------------------------------
local DummyLabel = setmetatable({}, { __index = function() return 0 end, __newindex = function() end })
local DummyParticle = setmetatable({ l = DummyLabel, k = {} }, { __index = function() return 0 end, __newindex = function() end })
local NullSound
NullSound = setmetatable({}, {
    __index = function() return NullSound end,
    __newindex = function() end,
    __call = function() return NullSound end,
})
local LiteSaved = {}

local function liteOverride(tbl, key, repl)
    if type(tbl) == "table" and type(rawget(tbl, key)) == "function" then
        table.insert(LiteSaved, { tbl, key, rawget(tbl, key) })
        tbl[key] = repl
    end
end

local function setLite(on)
    State.LiteMode = on
    if on then
        if #LiteSaved == 0 then
            if ParticlesOk then liteOverride(ParticlesModule, "spawn", function() return DummyParticle end) end
            if SfxOk then
                liteOverride(SfxModule, "play", function() return NullSound end)
                liteOverride(SfxModule, "playAt", function() return NullSound end)
            end
        end
        for _, p in ipairs(Refs.Particles) do
            pcall(function()
                for _, e in ipairs(p.live) do
                    if typeof(e.l) == "Instance" then e.l.Visible = false end
                end
            end)
        end
    else
        for _, s in ipairs(LiteSaved) do
            pcall(function() s[1][s[2]] = s[3] end)
        end
        table.clear(LiteSaved)
    end
end

---------------------------------------------------------------------
-- MISC: walkspeed, infinite jump, fly + tembus block
---------------------------------------------------------------------
-- Infinite jump: game dibuat mengira ada Antigravity Generator, jadi bisa lompat di udara
local OrigJammerOn = nil
local function infJumpWrapper(id, ...)
    -- dimatikan saat Clear / Farmer jalan (lompat harus normal)
    -- Build.AirJump: Dirt Farm sedang naik lewat lorong ujung
    if id == 4992 and (Build.AirJump or (Misc.InfJump and not AutoInput.active)) then
        return true
    end
    if OrigJammerOn then return OrigJammerOn(id, ...) end
    return false
end

local function hookJammer()
    local w = Refs.World
    if not w then return end
    local cur = rawget(w, "jammerOn")
    if cur == infJumpWrapper or type(cur) ~= "function" then return end
    OrigJammerOn = cur
    w.jammerOn = infJumpWrapper
end

local function unhookJammer()
    local w = Refs.World
    if w and rawget(w, "jammerOn") == infJumpWrapper and OrigJammerOn then
        w.jammerOn = OrigJammerOn
    end
end

local function setInfJump(on)
    Misc.InfJump = on
    if on then hookJammer() else unhookJammer() end
end

local function setGhost(on)
    Misc.Ghost = on
    if not on then
        Misc.UpHeld, Misc.DownHeld = false, false
        if Refs.World then Refs.World.ghost = false end
    end
    if UI.FlyPad then UI.FlyPad.Enabled = on end
end

local function setSpeed(pct)
    Misc.Speed = math.clamp(math.floor(tonumber(pct) or 100), 50, 500)
    if Misc.Speed == 100 and Refs.World then Refs.World.speedScale = 1 end
end

-- Kontrol gerak dicari terpisah dari UI tas; getter boleh diwariskan lewat __index.
local OrigIsDown = nil
function AutoInput.member(value, key)
    local ok, result = pcall(function() return value[key] end)
    if ok then return result end
end
function AutoInput.method(value)
    if type(value) ~= "table" then return nil end
    for _, key in ipairs({ "isDown", "isKeyDown" }) do
        local fn = AutoInput.member(value, key)
        if type(fn) == "function" then return fn, key end
    end
end
function AutoInput.key(first, second)
    local key = second ~= nil and second or first
    if type(key) ~= "string" then key = AutoInput.member(key, "Name") end
    if type(key) ~= "string" then return nil end
    key = string.lower(key)
    if key == "keyleft" or key == "left" or key == "a" then return "left" end
    if key == "keyright" or key == "right" or key == "d" then return "right" end
    if key == "keyjump" or key == "jump" or key == "space" or key == "up" or key == "w" then return "jump" end
    if key == "keydown" or key == "down" or key == "s" then return "down" end
end
local function isDownWrapper(...)
    local first, second = ...
    local key = AutoInput.key(first, second)
    if key then
        AutoInput.Reads = (AutoInput.Reads or 0) + 1
        AutoInput.LastRead = os.clock()
        if AutoInput.active then return AutoInput[key] == true end
        if Misc.Ghost then
            if key == "down" and Misc.DownHeld then return true end
            if key == "jump" and Misc.UpHeld then return true end
        end
    end
    if OrigIsDown then
        local down = OrigIsDown(...)
        if key and AutoInput.Raw then AutoInput.Raw[key] = down == true end -- untuk perekam gerakan
        return down
    end
    return false
end

function AutoInput.findInput()
    local best, bestFn, bestKey, bestSource, bestScore = nil, nil, nil, nil, -1
    local function candidate(value, source, score)
        local fn, key = AutoInput.method(value)
        if not fn then return end
        local ours = value == AutoInput.Menu and (fn == isDownWrapper or fn == AutoInput.Function)
        if not ours and type(isexecutorclosure) == "function" and value ~= MenuModule and value ~= Refs.Menu then
            local ok, owned = pcall(isexecutorclosure, fn)
            if ok and owned then return end
        end
        if type(AutoInput.member(value, "openBackpack")) == "function" then score = score + 25 end
        if type(AutoInput.member(value, "ui")) == "table" then score = score + 10 end
        if ours and AutoInput.World ~= Refs.World then
            score = score - 30
        elseif ours and (AutoInput.Reads or 0) > 0 and os.clock() - (AutoInput.LastRead or 0) < 2 then
            score = score + 35
        end
        if score > bestScore then
            best, bestFn, bestKey, bestSource, bestScore = value, fn, key, source, score
        end
    end
    local roots = {}
    for _, entry in ipairs({ { AutoInput.World == Refs.World and Refs.Input or false, "kontrol sebelumnya", 15 }, { Refs.Menu, "menu game", 65 },
        { Refs.StateOwner, "pemilik posisi", 60 }, { Refs.World, "world", 45 },
        { MenuModOk and MenuModule or false, "modul WorldMenu", 10 } }) do
        if type(entry[1]) == "table" then
            candidate(entry[1], entry[2], entry[3])
            roots[#roots + 1] = { value = entry[1], source = entry[2], score = entry[3], depth = 0 }
        end
    end
    if type(getconnections) == "function" then
        for _, entry in ipairs({
            { RunService, { "RenderStepped", "Heartbeat", "PreRender", "PreSimulation", "Stepped" } },
            { UserInputService, { "InputBegan", "InputEnded" } },
        }) do
            for _, name in ipairs(entry[2]) do
                local signal = AutoInput.member(entry[1], name)
                if signal then
                    local ok, connections = pcall(getconnections, signal)
                    if ok and type(connections) == "table" then
                        for _, connection in pairs(connections) do
                            local fn = AutoInput.member(connection, "Function")
                            if type(fn) == "function" and #roots < 120 then
                                roots[#roots + 1] = { value = fn, source = "callback " .. name, score = 85, depth = 0 }
                            end
                        end
                    end
                end
            end
        end
    end
    local queue, seen, cursor = roots, {}, 1
    local function push(value, source, score, depth)
        if #queue >= 1200 or seen[value] or (type(value) ~= "table" and type(value) ~= "function") then return end
        if value == G or value == _G or value == State or value == UI or value == AutoInput
            or value == Refs or value == ItemDB or value == Session then return end
        seen[value] = true
        queue[#queue + 1] = { value = value, source = source, score = score, depth = depth }
    end
    if type(getgc) == "function" then
        local ok, values = pcall(getgc, true)
        if ok and type(values) == "table" then
            local n = 0
            for _, value in pairs(values) do
                if type(value) == "table" then
                    candidate(value, "getgc", value == MenuModule and 10 or 50)
                elseif type(value) == "function" and type(getUpvalues) == "function" then
                    local own = false
                    if type(isexecutorclosure) == "function" then
                        local checked, result = pcall(isexecutorclosure, value)
                        own = checked and result
                    end
                    if not own then
                        local got, ups = pcall(getUpvalues, value)
                        if got and type(ups) == "table" then
                            for _, child in pairs(ups) do
                                if type(child) == "table" then
                                    candidate(child, "getgc.upvalue", 50)
                                    if AutoInput.method(child) or AutoInput.member(child, "input")
                                        or AutoInput.member(child, "Input") or AutoInput.member(child, "controls")
                                        or AutoInput.member(child, "Controller") then
                                        push(child, "getgc.upvalue", 45, 0)
                                    end
                                end
                            end
                        end
                    end
                end
                n = n + 1
                if n % 25 == 0 then Session.Breathe() end
            end
        end
    end
    while cursor <= #queue do
        local entry = queue[cursor]
        cursor = cursor + 1
        local value = entry.value
        if type(value) == "table" then
            candidate(value, entry.source, entry.score)
            if entry.depth < 4 then
                for _, key in ipairs({ "input", "Input", "controls", "Controls", "keys", "Keys",
                    "menu", "Menu", "controller", "Controller", "worldMenu", "state", "State" }) do
                    push(AutoInput.member(value, key), entry.source .. "." .. key, entry.score, entry.depth + 1)
                end
                local n = 0
                for key, child in next, value do
                    n = n + 1
                    if n > 40 then break end
                    if key ~= "fg" and key ~= "bg" and key ~= "slots" and key ~= "_G" and key ~= "_ENV" then
                        push(child, entry.source, entry.score - 1, entry.depth + 1)
                    end
                end
                local ok, mt = pcall(getmetatable, value)
                if ok and type(mt) == "table" then push(rawget(mt, "__index"), entry.source, entry.score - 5, entry.depth + 1) end
            end
        elseif type(value) == "function" and entry.depth < 4 and type(getUpvalues) == "function" then
            local score = entry.score
            if type(getconsts) == "function" then
                local ok, constants = pcall(getconsts, value)
                if ok and type(constants) == "table" then
                    local keys = 0
                    for _, constant in pairs(constants) do
                        if constant == "keyLeft" or constant == "keyRight" or constant == "keyJump" then keys = keys + 1 end
                    end
                    if keys >= 2 then score = score + 30 end
                end
            end
            local ok, values = pcall(getUpvalues, value)
            if ok and type(values) == "table" then
                for _, child in pairs(values) do push(child, entry.source .. ".upvalue", score, entry.depth + 1) end
            end
        end
        if cursor % 25 == 0 then Session.Breathe() end
    end
    AutoInput.ScanInfo = "objek " .. tostring(cursor - 1) .. " | skor " .. tostring(bestScore)
    return best, bestFn, bestKey, bestSource
end

function AutoInput.unbindMenu()
    local menu, key = AutoInput.Menu, AutoInput.Key
    if AutoInput.Hooked and OrigIsDown then
        local restored = false
        if type(hookfunction) == "function" then restored = pcall(hookfunction, AutoInput.Function, OrigIsDown) end
        if not restored and type(restorefunction) == "function" then restored = pcall(restorefunction, AutoInput.Function) end
        if not restored then
            AutoInput.active, Misc.UpHeld, Misc.DownHeld = false, false, false
            AutoInput.Error = "Kontrol lama belum bisa dilepas; kontrol manual dipertahankan"
            return false
        end
    elseif menu and key and rawget(menu, key) == isDownWrapper then
        pcall(rawset, menu, key, AutoInput.OwnValue)
    end
    if Refs.Input == menu then Refs.Input, Refs.InputSource = nil, nil end
    AutoInput.Menu, AutoInput.Key, AutoInput.Function, AutoInput.Hooked = nil, nil, nil, nil
    AutoInput.OwnValue, AutoInput.World, AutoInput.Source, AutoInput.Error, OrigIsDown = nil, nil, nil, nil, nil
    AutoInput.Reads = 0
    return true
end

function AutoInput.bindMenu(quick)
    local menu, fn, key, source
    if quick then
        menu, source = Refs.Menu, "menu game"
        fn, key = AutoInput.method(menu)
        if not fn then
            menu, source = MenuModOk and MenuModule or nil, "modul WorldMenu"
            fn, key = AutoInput.method(menu)
        end
    else
        menu, fn, key, source = AutoInput.findInput()
    end
    if menu == AutoInput.Menu and menu and key == AutoInput.Key
        and (fn == isDownWrapper or (AutoInput.Hooked and fn == AutoInput.Function)) then
        AutoInput.World = Refs.World
        Refs.Input, Refs.InputSource = menu, AutoInput.Source
        return true
    end
    if AutoInput.unbindMenu() == false then return false end
    if not menu then
        AutoInput.Source, AutoInput.Error = nil, "Pembaca tombol gerak belum ditemukan (" .. tostring(AutoInput.ScanInfo) .. ")"
        return false
    end
    OrigIsDown = fn
    local own = rawget(menu, key)
    local ok = pcall(rawset, menu, key, isDownWrapper)
    if not ok or AutoInput.member(menu, key) ~= isDownWrapper then
        if type(hookfunction) == "function" then
            local replacement = isDownWrapper
            if type(newcclosure) == "function" then
                local made, closure = pcall(newcclosure, isDownWrapper)
                if made and type(closure) == "function" then replacement = closure end
            end
            local hooked, original = pcall(hookfunction, fn, replacement)
            if hooked and type(original) == "function" then
                OrigIsDown, AutoInput.Hooked = original, true
            else
                OrigIsDown = nil
            end
        else
            OrigIsDown = nil
        end
        if not OrigIsDown then
            AutoInput.Error = "Kontrol ditemukan tetapi tidak bisa dipasang: " .. tostring(source) .. "." .. key
            return false
        end
    end
    AutoInput.Menu, AutoInput.Key, AutoInput.OwnValue = menu, key, own
    AutoInput.Function, AutoInput.Source, AutoInput.Error = fn, source .. "." .. key, nil
    AutoInput.World = Refs.World
    AutoInput.Reads = 0
    Refs.Input, Refs.InputSource = menu, AutoInput.Source
    return true
end
function AutoInput.status()
    return AutoInput.Error or ((AutoInput.Source or "belum terhubung") .. " | bacaan " .. tostring(AutoInput.Reads or 0))
end
-- Pemindaian penuh dijalankan oleh reconnect setelah jendela utama terbentuk.
Session.UnbindInput = AutoInput.unbindMenu
AutoInput.bindMenu(true)

-- Pasang walkspeed & fly tiap frame (game bisa menimpanya)
table.insert(Connections, RunService.Heartbeat:Connect(function()
    local w = Refs.World
    if not w or not alive() then return end
    if Misc.Speed ~= 100 then w.speedScale = Misc.Speed / 100 end
    if Misc.Ghost and w.ghost ~= true then w.ghost = true end
end))

---------------------------------------------------------------------
-- FARM LOOP: place semua dulu, baru break satu per satu
---------------------------------------------------------------------
local stopFarm

local function waitMs(ms, runId)
    task.wait(math.max(ms or 0, 10) / 1000)
    return State.Running and alive() and (not runId or State.RunId == runId)
end

local function validate()
    if Session.DoorTravel and Session.DoorTravel.Busy then return "Tunggu Teleport ID Door selesai dulu" end
    local doPlace = farmMode() ~= "Break saja"
    if not Refs.World then return "Data world belum ketemu. Tekan 'Hubungkan ke game'" end
    if next(farmOffsets()) == nil then return "Pilih tile dulu di Grid Tile" end
    if not getPlayerTile() then return "Kamu belum masuk world" end
    if doPlace and not farmBlock() then return "Pilih block dari inventori" end
    if farmMode() ~= "Place saja" and type(Refs.Punch) ~= "function" then
        return "Fungsi pukul game belum ditemukan; tekan Hubungkan ke game. Pembaca fungsi: "
            .. tostring(Refs.ConstantsAPI or "konstanta belum terbaca")
    end
    return nil
end

-- Rayman's Fist sedang dipakai? (fungsi asli game)
local function raymanOn()
    local w = Refs.World
    local f = w and rawget(w, "raymanOn")
    if type(f) ~= "function" then return false end
    local ok, on = pcall(f)
    return ok and on == true
end

-- Cari 2-3 tile target yang segaris dari karakter (8 arah, jarak 1-3),
-- sama seperti pukulan Rayman di game.
local RAY_DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local function raymanLine(px, py, active)
    local byKey = {}
    for _, a in ipairs(active) do byKey[a.x .. "," .. a.y] = a end
    local best, bestDir = nil, nil
    for _, d in ipairs(RAY_DIRS) do
        local line = {}
        for i = 1, 3 do
            local a = byKey[(px + d[1] * i) .. "," .. (py + d[2] * i)]
            if a then line[#line + 1] = a end
        end
        if #line >= 2 and #line > (best and #best or 0) then best, bestDir = line, d end
    end
    return best, bestDir
end

-- Kabarkan gerakan Rayman ke server (paket yang sama dengan game saat pukulan Rayman)
local function raymanAct(dir)
    local ok, s = pcall(Refs.State)
    if not ok or type(s) ~= "table" or not s.x then return end
    if NetOk and type(Net) == "table" and Net.act then
        pcall(Net.act.send, { kind = 4, x = s.x + dir[1], y = s.y - 0.475 + dir[2] })
    end
end

local function farmLoop(runId)
    local lastStatus, pendingBg = 0, {}
    local world = Refs.World
    local worldName, grid = world and rawget(world, "name"), world and world.fg
    local pausedForDrop = false
    local function live()
        return State.Running and alive() and State.RunId == runId and Refs.World == world
            and world.fg == grid and rawget(world, "name") == worldName and not State.DropPause
    end
    while State.Running and alive() and State.RunId == runId do
        if State.DropPause then pausedForDrop = true; task.wait(0.2); continue end
        if Refs.World ~= world or not world or world.fg ~= grid or rawget(world, "name") ~= worldName then
            local current = Refs.World
            if pausedForDrop and type(worldName) == "string" and worldName ~= ""
                and current and rawget(current, "name") == worldName then
                world, grid, pendingBg = current, current.fg, {}
                Drops.bindWorld()
            else stopFarm("World berubah; mulai Auto Farm lagi di world tujuan"); return end
        end
        pausedForDrop = false
        local doPlace, doBreak = farmMode() ~= "Break saja", farmMode() ~= "Place saja"
        local px, py = getPlayerTile()
        if not px then stopFarm("Karakter tidak ditemukan (keluar world?)"); return end
        local tiles = {}
        for _, o in ipairs(sortedOffsets()) do tiles[#tiles + 1] = { x = px + o.dx, y = py + o.dy } end

        if doBreak then
            local safe, reason = Drops.prepareWork(tiles, px, py, live)
            State.WorkReason, State.WaitingDrops = reason, #safe == 0
            tiles = safe
            if not live() then continue end
            if #tiles == 0 then
                State.LastAction = reason or "Menunggu tile bersih sebelum break"
                updateStatus()
                task.wait(0.25)
                continue
            end
        else
            State.WorkReason, State.WaitingDrops = nil, false
        end

        local acted, outOfBlock = false, false
        if doPlace then
            for _, t in ipairs(tiles) do
                if not live() then break end
                local key = t.x .. "," .. t.y
                if pendingBg[key] and (tileAt("fg", t.x, t.y) ~= 0 or not canBreak(tileAt("bg", t.x, t.y))) then
                    pendingBg[key] = nil
                end
                -- Finish a background layer after collecting the foreground
                -- rewards, before placing the next foreground block on it.
                if not pendingBg[key] and (not doBreak or Drops.tileReady(t)) then
                    local r, why = tryPlace(t.x, t.y)
                    if not live() then break end
                    if why == "place-error" then stopFarm(State.LastAction); return end
                    if r == "habis" then outOfBlock = true; break end
                    if r == "place" then acted = true; if not waitMs(State.PlaceMs, runId) then break end end
                end
            end
        end

        if doBreak and live() then
            local K, nextI, active = math.clamp(math.floor(State.MultiTarget or 1), 1, 5), 1, {}
            while live() do
                while #active < K and nextI <= #tiles do
                    local t = tiles[nextI]
                    nextI = nextI + 1
                    if Drops.tileReady(t) then active[#active + 1] = { x = t.x, y = t.y, n = 0 } end
                end
                if #active == 0 then break end
                local hits, rayDir
                if K > 1 and raymanOn() then hits, rayDir = raymanLine(px, py, active) end
                if not rayDir then hits = { active[1] } end
                local ready = true
                for _, a in ipairs(hits) do if not Drops.tileReady(a) then ready = false; a.done = true end end
                if not ready then rayDir = nil end
                local t0, hit, broke = os.clock(), false, false
                if rayDir then raymanAct(rayDir) end
                for i, a in ipairs(hits) do
                    if not live() then break end
                    if i > 1 then task.wait(0.05) end
                    if not live() then break end
                    local clear, blocker = Drops.tileReady(a)
                    if not clear then
                        a.done = true
                        State.WorkReason, State.LastAction = Drops.blockReason(blocker), Drops.blockReason(blocker)
                    else
                        local r, why = tryBreak(a.x, a.y, nil, true, 0.18, live)
                        if not live() then break end
                        if why == "native-missing" or why == "punch-error" then
                            stopFarm(State.LastAction); return
                        end
                        if r or why == "punch-rejected" then
                            a.n = a.n + 1
                            hit = true
                            acted = acted or r ~= nil
                        end
                        if r == "broke" then
                            broke, a.done = true, true -- collect before another layer or place cycle
                            local key = a.x .. "," .. a.y
                            pendingBg[key] = State.BreakBackground and tileAt("fg", a.x, a.y) == 0
                                and canBreak(tileAt("bg", a.x, a.y)) or nil
                        elseif a.n >= 80 then
                            stopFarm(("Tile (%d,%d) belum berubah setelah %d percobaan. %s")
                                :format(a.x, a.y, a.n, State.LastAction))
                            return
                        elseif r == nil and why ~= "punch-rejected" then a.done = true end
                    end
                    a.used = true
                end
                local nextActive = {}
                for _, a in ipairs(active) do if not a.done and not a.used then nextActive[#nextActive + 1] = a end end
                for _, a in ipairs(hits) do
                    a.used = nil
                    if not a.done then nextActive[#nextActive + 1] = a end
                end
                active = nextActive
                if hit then
                    local gap = ((State.Override and State.Override.breakMs) or State.BreakMs) / 1000
                    if rayDir then gap = math.max(gap, 0.35) end
                    local rest = gap - (os.clock() - t0)
                    if rest > 0.005 then task.wait(rest) end
                end
                if broke and State.AfterBreakMs > 0 then task.wait(State.AfterBreakMs / 1000) end
                if live() and os.clock() - lastStatus >= 1 then
                    lastStatus = os.clock()
                    updateStatus()
                end
            end
        end
        if not State.Running or not alive() or State.RunId ~= runId then break end
        if State.DropPause then continue end
        if not acted then
            local sel = farmBlock()
            if outOfBlock or (doPlace and sel and invCount(sel) <= 0) then
                stopFarm("Block " .. itemName(sel) .. " di inventori habis"); return
            end
            if not waitMs((State.Override and State.Override.breakMs) or State.BreakMs, runId) then break end
        end
        State.Cycles = State.Cycles + 1
        if os.clock() - lastStatus > 1 then lastStatus = os.clock(); updateStatus() end
    end
    updateStatus()
end


local function setRunningVisual()
    if State.Override then return end -- dijalankan Pabrik: tombol Auto Farm tidak diubah
    if UI.FarmToggle then pcall(function() UI.FarmToggle:Set(State.Running) end) end
    if UI.GridStart and UI.GridMode == "farm" then
        UI.GridStart.Text = State.Running and "STOP" or "START"
        UI.GridStart.BackgroundColor3 = State.Running and Color3.fromRGB(200, 60, 60) or Color3.fromRGB(46, 160, 90)
    end
end

stopFarm = function(reason)
    State.Running = false
    State.RunId = (State.RunId or 0) + 1
    State.FarmError = reason
    setRunningVisual()
    if reason and not State.Quiet then
        notify("Auto Farm berhenti", reason, 4)
        Hook.send("stop", "Auto Farm berhenti: " .. reason)
    end
    updateStatus()
end

-- Auto Farm, Clear & Farmer tidak boleh jalan bersamaan
local stopClear, stopFarmer

local function startFarm()
    if State.Running then return end
    local err = validate()
    if err then
        stopFarm(err)
        return
    end
    if Splice.Running and Splice.stop then Splice.stop("Dihentikan karena Auto Farm dimulai") end
    if Pabrik.Running and Pabrik.stop then Pabrik.stop("Dihentikan karena Auto Farm dimulai") end
    if Build.Running and Build.stop then Build.stop("Dihentikan karena Auto Farm dimulai") end
    if Clear.Running and stopClear then stopClear("Dihentikan karena Auto Farm dimulai") end
    if Farmer.Running and stopFarmer then stopFarmer("Dihentikan karena Auto Farm dimulai") end
    table.clear(HitCount)
    table.clear(PlacedAt)
    State.DropPause, State.WaitingDrops, State.WorkReason = false, false, nil
    State.DropError, State.DropOffUntil = nil, 0
    State.FarmError = nil
    State.Running = true
    State.RunId = (State.RunId or 0) + 1
    setRunningVisual()
    updateStatus()
    local runId = State.RunId
    task.spawn(function()
        local ok, err = xpcall(function() farmLoop(runId) end, function(message)
            if debug and type(debug.traceback) == "function" then
                return debug.traceback(tostring(message), 2)
            end
            return tostring(message)
        end)
        if not ok and alive() and State.RunId == runId then
            warn("[Xoercy.net Farm] " .. tostring(err))
            stopFarm("Farm error: " .. tostring(err))
        end
    end)
end


-- Fungsi untuk UI dikumpulkan di sini (Luau batasi 200 variabel per file)
local Auto = {}
do (function() -- fungsi sendiri: variabel di dalam tidak ikut batas 200 local
---------------------------------------------------------------------
-- GERAK OTOMATIS (dipakai Clear World & Farmer)
---------------------------------------------------------------------
-- Cara kerja:
--   - Jalan dicari pakai A* sesuai fisika game (jalan, jatuh, lompat naik 1-3 tile).
--   - Karakter digerakkan dengan "menekan" tombol, sama seperti main biasa.
--   - Tidak pakai fly / noclip karena server me-rollback.
--   - Kalau tidak ada pijakan, taruh block dari inventori (jembatan / tangga).
local floor, abs = math.floor, math.abs

local Move = { Placed = 0 }  -- jumlah block pijakan yang dipasang
local BadEdge = {}           -- jalur yang barusan gagal (dihindari dulu)
local ClearFail, FarmerFail = {}, {}
local BreakTimes = {}        -- tile yang terus balik lagi setelah pecah
local Reach = nil            -- daftar tile yang bisa dijangkau (cache)

local function autoOn()
    return (Clear.Running or Farmer.Running or Splice.Roaming or Pabrik.Running or Build.Running or Move.Homing
        or Vend.Running or Move.WorkCollect or Build.Clearing or Build.Putting or Build.Breaking) and alive()
end

local function setMoveStatus(text)
    if Clear.Running then
        Clear.Status = text
    elseif Farmer.Running then
        Farmer.Status = text
    elseif Splice.Roaming then
        Splice.Status = text
    elseif Build.Running then
        Build.Status = text
    elseif Pabrik.Running then
        Pabrik.Status = text
    elseif Vend.Running then
        Vend.Status = text
    end
end

local function skipTile(tbl, idx, sec)
    tbl[idx] = os.clock() + (sec or 30)
end

local function skipped(tbl, idx, now)
    local t = tbl[idx]
    if not t then return false end
    if (now or os.clock()) >= t then
        tbl[idx] = nil
        return false
    end
    return true
end

local function skippedCount(tbl)
    local n, now = 0, os.clock()
    for _, t in pairs(tbl) do
        if t > now then n += 1 end
    end
    return n
end

local function hudRange(name, def)
    local f = Refs.Hud and Refs.Hud[name]
    if type(f) == "function" then
        local ok, r = pcall(f)
        if ok and type(r) == "number" and r > 0 then return r end
    end
    return def
end

local function punchReach() return hudRange("punchRange", 2.5) end
local function buildReach() return hudRange("buildRange", 2.5) end

local function playerState()
    if not Refs.State then return nil end
    local ok, s = pcall(Refs.State)
    if ok and type(s) == "table" and type(s.x) == "number" and type(s.y) == "number" and s.active ~= false then
        return s
    end
    return nil
end

local function fgIdAt(x, y)
    local w = Refs.World
    local row = w and w.fg[y]
    return (row and row[x]) or 0
end

local function fgItemAt(x, y)
    local id = fgIdAt(x, y)
    if id ~= 0 then return ItemDB[id] end
    return nil
end

-- Tile padat? (sama dengan cek tabrakan game)
local function solidAt(x, y)
    local w = Refs.World
    if not w then return true end
    if x < 0 or x >= w.w or y >= w.h then return true end
    if y < 0 then return false end
    local it = fgItemAt(x, y)
    if not it then return false end
    if fgIdAt(x, y) == Build.PLATFORM_ID then return false end
    if it.combiner then
        local ok, shut = pcall(w.combinerShut, x, y)
        return (not ok) or (shut and true or false)
    end
    if it.vip then -- pintu VIP: padat kalau kamu tidak punya akses
        local ok, may = pcall(w.vipMay, x, y)
        return not (ok and may)
    end
    if it.entrance then
        local sw = w.switches and w.switches[y * w.w + x]
        if it.gate then
            return not (sw and sw.off == true)
        end
        if sw and sw.public then return false end
        local ok, may = pcall(function() return w.areas.mayBuild(w.lock, x, y) end)
        return not (ok and may)
    end
    return it.solid and true or false
end

-- Tile berbahaya (lava, duri, laser)
local function hazardAt(x, y)
    local it = fgItemAt(x, y)
    return it ~= nil and (it.deadly or it.hurts or it.laser) and true or false
end

local function platformAt(x, y)
    local it = fgItemAt(x, y)
    return it ~= nil and (it.platform or fgIdAt(x, y) == Build.PLATFORM_ID) and true or false
end

local function openAt(x, y)
    return not solidAt(x, y) and not hazardAt(x, y)
end

-- Ada pijakan aman di bawah tile ini?
local function realSupport(x, y)
    return not hazardAt(x, y + 1) and (solidAt(x, y + 1) or platformAt(x, y + 1))
end

-- Target kelihatan dari badan? (tidak terhalang lantai / atap padat di antaranya)
-- Panen lewat block bisa, tapi drop-nya jatuh di balik block dan tidak terambil.
function Move.los(nx, ny, tx, ty)
    if ty - ny >= 2 then
        for y = ny + 1, ty - 1 do
            if solidAt(tx, y) then return false end
        end
    elseif ny - ty >= 2 then
        for y = ty + 1, ny - 1 do
            if solidAt(tx, y) then return false end
        end
    end
    return true
end

-- Tile masuk jangkauan? (bentuk kotak di sekitar badan)
local function stateReaches(s, tx, ty, R)
    return abs(tx + 0.5 - s.x) <= R and abs(ty + 0.5 - (s.y - 0.475)) <= R
end

-- Boleh pecah di sini? (cek lock)
local function canWorkAt(x, y)
    local w = Refs.World
    local ok, res = pcall(function()
        if w.areas and type(w.areas.mayBuild) == "function" and not w.areas.mayBuild(w.lock, x, y) then
            return false
        end
        if type(w.builderOk) == "function" and not w.builderOk(x, y, false) then
            return false
        end
        return true
    end)
    return (not ok) or res
end

-- ---------- Block pijakan ----------
local function scaffoldId()
    local id, use
    if Build.Clearing then
        for _, slot in ipairs(Refs.inventoryEntries()) do
            if string.lower(itemName(slot.id)) == "dirt" then id, use = slot.id, true break end
        end
    elseif Clear.Running then
        id, use = Clear.ScaffoldId, Clear.UseBlock
    elseif Farmer.Running then
        id, use = Farmer.ScaffoldId, Farmer.UseBlock
    end -- Bangun Lahan tidak pakai pijakan (jalan di atas baris yang sedang dibangun)
    if use and id and invCount(id) > 0 then return id end
    return nil
end

-- Boleh taruh block di sini? (kosong + izin bangun)
local function placeOk(x, y)
    local sp = Build.Clearing and Refs.World and Refs.World.spawn
    if sp and abs(sp.X - x) <= 3 and abs(sp.Y - y) <= 3 then return false end
    local w = Refs.World
    if not w or x < 0 or y < 0 or x >= w.w or y >= w.h then return false end
    if fgIdAt(x, y) ~= 0 then return false end
    local ok, res = pcall(function()
        if w.areas and type(w.areas.canEdit) == "function" and not w.areas.canEdit(x, y) then return false end
        if type(w.builderOk) == "function" and not w.builderOk(x, y, true) then return false end
        return true
    end)
    return (not ok) or res
end

local function placeScaffold(x, y)
    local id = scaffoldId()
    if not id or not placeOk(x, y) then return false end
    local s = playerState()
    if not s or not stateReaches(s, x, y, buildReach() - 0.05) then return false end
    sendSetTile("fg", x, y, id) -- place lewat fungsi game
    if Refs.Inv then pcall(function() Refs.Inv:remove(id, 1) end) end
    Move.Placed += 1
    return true
end

local function worldVersion()
    -- berubah tiap ada block / pohon yang berubah, supaya cache jangkauan tidak basi
    return Clear.Broken + Farmer.Harvested + Farmer.Planted + Move.Placed + Splice.Planted
        + Pabrik.Harvested + Pabrik.Planted + Build.Placed + Build.Harvested + Build.Planted + Build.Dug
        + State.Placed + State.Broken
end

local function startNode(s)
    local ny = floor(s.y - 0.475)
    local nx = floor(s.x)
    if realSupport(nx, ny) then return nx, ny end
    local a, b = floor(s.x - 0.3), floor(s.x + 0.3 - 0.0001)
    for _, c in ipairs({ a, b }) do
        if c ~= nx and realSupport(c, ny) then return c, ny end
    end
    return nx, ny
end

-- ---------- Antrian prioritas untuk A* ----------
local function heapPush(hf, hi, n, f, i)
    n += 1
    local k = n
    while k > 1 do
        local p = k // 2
        if hf[p] <= f then break end
        hf[k], hi[k] = hf[p], hi[p]
        k = p
    end
    hf[k], hi[k] = f, i
    return n
end

local function heapPop(hf, hi, n)
    local top = hi[1]
    local lf, li = hf[n], hi[n]
    hf[n], hi[n] = nil, nil
    n -= 1
    if n > 0 then
        local k = 1
        while true do
            local c = k * 2
            if c > n then break end
            if c < n and hf[c + 1] < hf[c] then c += 1 end
            if lf <= hf[c] then break end
            hf[k], hi[k] = hf[c], hi[c]
            k = c
        end
        hf[k], hi[k] = lf, li
    end
    return top, n
end

-- ---------- A* ----------
-- Cari jalan termurah ke tempat yang bisa memukul salah satu target.
-- Langkah yang bisa dipakai:
--   walk   : geser 1 tile (+ taruh block kalau perlu)
--   fall   : jalan ke pinggir lalu jatuh
--   jump   : lompat naik 1-3 tile
--   gap    : lompati lubang 1-2 tile
--   stair  : tangga lahan: lompat naik 2 lewat lubang ke lorong setinggi 1 tile
--   pillar : lompat lalu taruh block di bawah kaki (naik 1)
local MAX_EXPAND = 8000
local BLOCK_COST = 2

local function reachOffsets(R)
    return floor(R), math.ceil(-R + 0.025), floor(R + 0.025)
end

local function astar(sx, sy, goals, gx, gy, R, useBlock)
    local w = Refs.World
    if not w then return nil, false, {} end
    local W, H = w.w, w.h
    local WH = W * H
    local dxm, dyLo, dyHi = reachOffsets(R)
    local oC, sC, bC = {}, {}, {}

    local function open(x, y)
        if x < 0 or x >= W or y >= H then return false end
        if y < 0 then return true end
        local i = y * W + x
        local v = oC[i]
        if v == nil then
            v = openAt(x, y)
            oC[i] = v
        end
        return v
    end

    local function sup(x, y)
        if x < 0 or x >= W or y < 0 or y >= H then return false end
        local i = y * W + x
        local v = sC[i]
        if v == nil then
            v = realSupport(x, y)
            sC[i] = v
        end
        return v
    end

    local function buildable(x, y)
        if not useBlock or x < 0 or x >= W or y < 0 or y >= H then return false end
        local i = y * W + x
        local v = bC[i]
        if v == nil then
            v = placeOk(x, y)
            bC[i] = v
        end
        return v
    end

    local function h(x, y)
        local dx = abs(gx - x) - R
        local dyRaw = gy - y
        local dy = abs(dyRaw) - R
        local vw = (dyRaw < 0) and 1.5 or 0.5
        return (dx > 0 and dx or 0) + vw * (dy > 0 and dy or 0)
    end

    local function isGoal(nx, ny)
        -- goals.maxY: tempat berdiri tidak boleh lebih bawah dari ini (Bangun Lahan)
        if goals.maxY and ny > goals.maxY then return false end
        for ty = ny + dyLo, ny + dyHi do
            if ty >= 0 and ty < H then
                local base = ty * W
                for tx = nx - dxm, nx + dxm do
                    -- jangan berdiri tepat di atas target (noSelf: juga jangan di dalam tile target)
                    if tx >= 0 and tx < W and goals[base + tx] and not (tx == nx and ty == ny + 1)
                        and not (goals.noSelf and tx == nx and ty == ny)
                        and not (goals.los and ty - ny >= 2 and not open(tx, ny + 1))
                        and not (goals.los and ny - ty >= 2 and not open(tx, ny - 1)) then
                        return true
                    end
                end
            end
        end
        return false
    end

    local ex, ey, ek, ec, eb = {}, {}, {}, {}, {}
    local n = 0
    local function add(x, y, kind, cost, build)
        n += 1
        ex[n], ey[n], ek[n], ec[n], eb[n] = x, y, kind, cost, build
    end

    local function expand(x, y)
        n = 0
        for s = -1, 1, 2 do
            local ax = x + s
            if open(ax, y) then
                if sup(ax, y) then
                    add(ax, y, "walk", 1, false)
                else
                    if buildable(ax, y + 1) then
                        add(ax, y, "walk", 1 + BLOCK_COST, true)
                    end
                    -- jatuh sampai ketemu pijakan
                    local fy = y + 1
                    while fy < H and fy - y <= 40 and open(ax, fy) and not sup(ax, fy) do
                        fy += 1
                    end
                    if fy < H and open(ax, fy) and sup(ax, fy) then
                        add(ax, fy, "fall", 1 + 0.5 * (fy - y), false)
                    end
                    -- lompati lubang 1-2 tile
                    if open(x, y - 1) and open(x, y - 2) then
                        for dist = 2, 3 do
                            local mx = x + (dist - 1) * s
                            if not (open(mx, y) and open(mx, y - 1) and open(mx, y - 2)) then break end
                            if dist == 3 and sup(mx, y) then break end
                            local bx = x + dist * s
                            if open(bx, y - 1) and open(bx, y - 2) then
                                for k = 0, 2 do
                                    if not open(bx, y + k) then break end
                                    if sup(bx, y + k) then
                                        add(bx, y + k, "gap", dist + 0.5 + 0.5 * k, false)
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end
            -- lompat naik (atas kepala harus kosong)
            for dy = 1, 3 do
                if not open(x, y - dy) then break end
                if open(x, y - dy - 1) and open(ax, y - dy) and sup(ax, y - dy) and open(ax, y - dy - 1) then
                    add(ax, y - dy, "jump", 1 + 1.5 * dy, false)
                end
            end
            -- tangga lahan: naik 1-2 tile ke lorong setinggi 1 tile (atapnya pas di atas kepala,
            -- jadi lompat biasa tidak muat). Rapat ke dinding, lompat, geser masuk di puncak.
            for dy = 1, 2 do
                if open(x, y - 1) and (dy == 1 or open(x, y - 2)) and open(ax, y - dy) and sup(ax, y - dy)
                    and not (open(x, y - dy - 1) and open(ax, y - dy - 1)) then
                    add(ax, y - dy, "stair", 3 + 1.5 * dy, false)
                end
            end
        end
        -- naik 1 pakai block
        if useBlock and open(x, y - 1) and open(x, y - 2) and open(x, y - 3) and buildable(x, y) then
            add(x, y - 1, "pillar", 2 + BLOCK_COST, true)
        end
        return n
    end

    local startI = sy * W + sx
    local g, came, kind, buildOf, closed = { [startI] = 0 }, {}, {}, {}, {}
    local hf, hi, hn = {}, {}, 0
    hn = heapPush(hf, hi, hn, h(sx, sy), startI)
    local expanded = 0
    local now = os.clock()

    while hn > 0 do
        local cur
        cur, hn = heapPop(hf, hi, hn)
        if not closed[cur] then
            closed[cur] = true
            local cx, cy = cur % W, cur // W
            if isGoal(cx, cy) then
                local path = {}
                local i = cur
                while i ~= startI do
                    local p = came[i]
                    table.insert(path, 1, {
                        fx = p % W, fy = p // W, x = i % W, y = i // W,
                        kind = kind[i], build = buildOf[i], key = p * WH + i,
                    })
                    i = p
                end
                return path, false, closed
            end
            expanded += 1
            if expanded > (goals.maxExpand or MAX_EXPAND) then return nil, false, closed end
            if expanded % 400 == 0 then
                task.wait()
                if not autoOn() then return nil, false, closed end
            end
            local gc = g[cur]
            local cnt = expand(cx, cy)
            for k = 1, cnt do
                local ni = ey[k] * W + ex[k]
                if not closed[ni] then
                    local bad = BadEdge[cur * WH + ni]
                    if not (bad and bad > now) then
                        local ng = gc + ec[k]
                        local old = g[ni]
                        if old == nil or ng < old then
                            g[ni], came[ni], kind[ni], buildOf[ni] = ng, cur, ek[k], eb[k]
                            hn = heapPush(hf, hi, hn, ng + h(ex[k], ey[k]), ni)
                        end
                    end
                end
            end
        end
    end
    return nil, true, closed -- tidak ada jalan sama sekali
end

-- Semua tile yang bisa dijangkau dari area ini
local function reachableTileSet(closed, W, R)
    local set = {}
    local dxm, dyLo, dyHi = reachOffsets(R)
    local n = 0
    for i in pairs(closed) do
        local x, y = i % W, i // W
        for dy = dyLo, dyHi do
            local ty = y + dy
            if ty >= 0 then
                local base = ty * W
                for dx = -dxm, dxm do
                    local tx = x + dx
                    if tx >= 0 and tx < W then set[base + tx] = true end
                end
            end
        end
        n += 1
        if n % 500 == 0 then task.wait() end
    end
    return set
end

-- Simpan daftar tile terjangkau, supaya tile di seberang jurang langsung dilewati
-- (tidak cari jalan berulang yang bikin karakter diam).
local function reachFilter(startI, R, useBlock)
    local c = Reach
    if c and c.world == Refs.World and c.start == startI and c.R == R and c.block == useBlock
        and c.ver == worldVersion() and os.clock() - c.at < 30 then
        return c.set
    end
    return nil
end

local function storeReach(startI, R, useBlock, closed)
    Reach = {
        world = Refs.World, start = startI, R = R, block = useBlock, ver = worldVersion(), at = os.clock(),
        set = reachableTileSet(closed, Refs.World.w, R),
    }
end

-- ---------- Gerakkan karakter ----------
local function releaseInput()
    AutoInput.left, AutoInput.right, AutoInput.jump, AutoInput.down = false, false, false, false
end

local function frame()
    task.wait()
    return autoOn()
end

local function waitAuto(ms)
    task.wait(math.max(ms or 0, 30) / 1000)
    return autoOn()
end

-- ===== ANIMASI AKSI (hanya tampilan di layar sendiri, tidak mengirim apa pun ke server) =====
-- Tangan karakter mengarah ke tile (sama seperti saat pemain memukul / memasang sendiri).
function Anim.swing(x, y, kind)
    if not (Anim.fn and Anim.idx and Anim.set) then return end
    local s = playerState()
    local facing = (s and x + 0.5 < s.x) and -1 or 1
    pcall(Anim.set, Anim.fn, Anim.idx, { t = os.clock(), x = x + 0.5, y = y + 0.5, facing = facing, kind = kind })
end

-- Efek asap kecil saat block dipasang (pakai efek "place" game)
function Anim.puff(x, y)
    local list = Refs.Particles
    if not list or #list == 0 then return end
    local pick = Anim.Particles
    if not pick then
        local worldGui = PlayerGui:FindFirstChild("GameGui")
        worldGui = worldGui and worldGui:FindFirstChild("World")
        for _, p in ipairs(list) do
            local ok, inWorld = pcall(function()
                return worldGui ~= nil and typeof(p.parent) == "Instance" and p.parent:IsDescendantOf(worldGui)
            end)
            if ok and inWorld then
                pick = p
                break
            end
        end
        pick = pick or list[1]
        Anim.Particles = pick
    end
    pcall(function() pick:place(x + 0.5, y + 0.5) end)
end

function Anim.place(x, y, id)
    local it = ItemDB[id]
    local seed = it and it.kind == "seed"
    Anim.swing(x, y, "build")
    if not seed then Anim.puff(x, y) end
end

-- Jalan ke targetX, lepas tombol saat sudah cukup dekat untuk berhenti
local function steerX(s, targetX, tol)
    local dx = targetX - s.x
    local vx = s.vx or 0
    local decel = s.grounded and 48 or 17
    local dir = 0
    if abs(dx) > tol then
        dir = dx > 0 and 1 or -1
        if vx * dir > 0 and (vx * vx) / (2 * decel) >= abs(dx) - tol * 0.5 then
            dir = 0
        end
    end
    AutoInput.left = dir < 0
    AutoInput.right = dir > 0
end

-- Jalan sampai berdiri di tengah tile tujuan
local function execWalk(tx, ty)
    local cx = tx + 0.5
    local s0 = playerState()
    if not s0 then return false end
    local limit = 1.5 + abs(cx - s0.x) * 0.35
    local t0 = os.clock()
    while frame() do
        local s = playerState()
        if not s or s.dead then return false end
        local nx, ny = floor(s.x), floor(s.y - 0.475)
        if s.grounded and ny ~= ty then return false end
        steerX(s, cx, 0.1)
        if nx == tx and abs(s.x - cx) <= 0.2 and s.grounded and abs(s.vx or 0) < 2 then
            AutoInput.left, AutoInput.right = false, false
            return true
        end
        if os.clock() - t0 > limit then return false end
    end
    return false
end

-- Jalan ke pinggir lalu jatuh ke tile tujuan
local function execFall(e)
    local cx = e.x + 0.5
    local limit = 1.5 + 0.3 * (e.y - e.fy)
    local t0 = os.clock()
    while frame() do
        local s = playerState()
        if not s or s.dead then return false end
        steerX(s, cx, 0.1)
        if s.grounded then
            local nx, ny = floor(s.x), floor(s.y - 0.475)
            if ny == e.y then
                if nx == e.x and abs(s.x - cx) <= 0.25 then return true end
            elseif ny ~= e.fy then
                return false
            end
        end
        if os.clock() - t0 > limit then return false end
    end
    return false
end

-- Lompat naik ke tile sebelah
local function execJump(e)
    if not execWalk(e.fx, e.fy) then return false end
    local dy = e.fy - e.y
    local top = e.y + 1                               -- tinggi kaki di tujuan
    local releaseY = top - ((dy == 1) and 0 or 0.4)   -- lepas lompat di sini (kepala tidak kebentur)
    local cx = e.x + 0.5
    releaseInput()
    if not frame() then return false end              -- lepas 1 frame supaya lompat terbaca
    AutoInput.jump = true
    local t0 = os.clock()
    local airborne = false
    while frame() do
        local s = playerState()
        if not s or s.dead then return false end
        if not s.grounded then airborne = true end
        if AutoInput.jump and (s.y <= releaseY or (airborne and (s.vy or 0) >= 0)) then
            AutoInput.jump = false
        end
        if s.y <= top + 0.25 then
            steerX(s, cx, 0.1)
        else
            steerX(s, e.fx + 0.5, 0.15)
        end
        if airborne and s.grounded then
            local nx, ny = floor(s.x), floor(s.y - 0.475)
            if ny == e.y then
                if nx == e.x and abs(s.x - cx) <= 0.25 then
                    AutoInput.jump = false
                    return true
                end
            else
                return false
            end
        end
        if not airborne and os.clock() - t0 > 0.35 then return false end
        if os.clock() - t0 > 1.8 then return false end
    end
    return false
end

-- Lompati lubang: ancang-ancang, lompat di ujung, rem di udara
local function execGap(e)
    if not execWalk(e.fx, e.fy) then return false end
    local s0 = playerState()
    if not s0 then return false end
    local dir = (e.x > e.fx) and 1 or -1
    local takeoff = e.fx + 0.5 + dir * 0.6
    local startY = s0.y
    local cx = e.x + 0.5
    releaseInput()
    local t0 = os.clock()
    local jumped, airborne, jumpAt = false, false, 0
    while frame() do
        local s = playerState()
        if not s or s.dead then return false end
        if not jumped then
            AutoInput.left, AutoInput.right = dir < 0, dir > 0
            if (s.x - takeoff) * dir >= 0 or not s.grounded then
                jumped, jumpAt = true, os.clock()
                AutoInput.jump = s.grounded
            end
        else
            if not s.grounded then airborne = true end
            if AutoInput.jump and (s.y <= startY - 1 or (airborne and (s.vy or 0) >= 0)) then
                AutoInput.jump = false
            end
            steerX(s, cx, 0.1)
            if airborne and s.grounded then
                local nx, ny = floor(s.x), floor(s.y - 0.475)
                if ny == e.y then
                    if nx == e.x and abs(s.x - cx) <= 0.25 then return true end
                else
                    return false
                end
            end
            if not airborne and os.clock() - jumpAt > 0.35 then return false end
        end
        if os.clock() - t0 > 2.2 then return false end
    end
    return false
end

-- Tangga lahan: naik 1-2 tile ke lorong setinggi 1 tile (lewat lubang tangga / keluar dari lubang).
-- Cara main manual: berdiri rapat ke sisi tujuan, lompat, tekan arah tujuan SETELAH badan naik
-- (kalau ditekan terlalu cepat badan masuk ke bawah block tujuan -> kepala kebentur -> jatuh),
-- saat kepala menempel atap lorong kaki sudah di atas block tujuan -> geser masuk. 3 cara dicoba.
function Move.execStair(e)
    if not execWalk(e.fx, e.fy) then return false end
    local dir = (e.x > e.fx) and 1 or -1
    local top = e.y + 1 -- tinggi kaki di tujuan (atas block pijakan)
    local hug = e.fx + 0.5 + dir * 0.17
    for try = 1, 3 do
        -- rapat ke dinding sisi tujuan
        local t0 = os.clock()
        while frame() do
            local s = playerState()
            if not s or s.dead then return false end
            steerX(s, hug, 0.03)
            if abs(s.x - hug) <= 0.06 and abs(s.vx or 0) < 1 then break end
            if os.clock() - t0 > 0.8 then break end
        end
        releaseInput()
        if not frame() then return false end
        local s0 = playerState()
        if not s0 then return false end
        local y0 = s0.y
        AutoInput.jump = true
        t0 = os.clock()
        local airborne, landed = false, nil
        while frame() do
            local s = playerState()
            if not s or s.dead then return false end
            if not s.grounded then airborne = true end
            if AutoInput.jump and (s.y <= top - 0.1 or (airborne and (s.vy or 0) >= 0)) then
                AutoInput.jump = false -- sudah setinggi tujuan / kena atap
            end
            -- Saat lompat di bawah atap lorong, kepala menempel di atap +-0.18 dtk dan kaki sudah di atas block
            -- tujuan: tekan arah di saat itu -> badan langsung masuk lorong (tidak perlu diangkat game).
            -- Tombol arah JANGAN ditekan di lantai: badan masuk ke bawah block tujuan -> kepala kebentur -> jatuh.
            -- coba 1: saat kaki sudah setinggi atas block tujuan (menempel atap)
            -- coba 2: setelah naik 0.15 tile (menempel sisi block, game mengangkat badan s/d 0.3 tile)
            -- coba 3: saat kaki 0.25 tile di bawah atas block
            local press = (try == 1 and s.y <= top + 0.02) or (try == 2 and s.y <= y0 - 0.15) or (try == 3 and s.y <= top + 0.25)
            if airborne and press then
                AutoInput.right, AutoInput.left = dir > 0, dir < 0
            else
                steerX(s, hug, 0.03)
            end
            if airborne and s.grounded then
                landed = floor(s.y - 0.475)
                break
            end
            if not airborne and os.clock() - t0 > 0.35 then break end
            if os.clock() - t0 > 1.8 then break end
        end
        releaseInput()
        if landed == e.y then
            return execWalk(e.x, e.y) -- sudah di lorong atas: ke tengah tile tujuan
        end
        if landed ~= nil and landed ~= e.fy then return false end -- jatuh ke tempat lain
        if not execWalk(e.fx, e.fy) then return false end
    end
    return false
end

-- Naik 1 tile: lompat, taruh block di bawah kaki, lalu mendarat di atasnya.
-- Block ditaruh agak telat supaya posisi di server sudah ikut naik.
local function execPillar(e)
    if not execWalk(e.fx, e.fy) then return false end
    if fgIdAt(e.fx, e.fy) ~= 0 then return false end
    releaseInput()
    if not frame() then return false end
    AutoInput.jump = true
    local t0 = os.clock()
    local placed, airborne = false, false
    while frame() do
        local s = playerState()
        if not s or s.dead then return false end
        if not s.grounded then airborne = true end
        steerX(s, e.fx + 0.5, 0.12)
        if AutoInput.jump and (s.y < e.fy - 0.9 or (airborne and (s.vy or 0) >= 0)) then
            AutoInput.jump = false
        end
        if not placed and airborne and s.y < e.fy - 0.25 and ((s.vy or 0) > -6 or s.y < e.fy - 0.8) then
            placed = placeScaffold(e.fx, e.fy)
            if not placed then return false end
        end
        if s.grounded and airborne then
            local nx, ny = floor(s.x), floor(s.y - 0.475)
            return placed and nx == e.x and ny == e.y
        end
        if not airborne and os.clock() - t0 > 0.35 then return false end
        if os.clock() - t0 > 1.8 then return false end
    end
    return false
end

local function followPath(path, cancel)
    local i = 1
    while i <= #path do
        if not autoOn() then return false end
        if cancel and cancel() then releaseInput(); return false, "cancelled" end
        local e = path[i]
        local last, ok = i, false
        if e.kind == "walk" then
            -- langkah searah digabung jadi satu gerakan
            local dir = e.x - e.fx
            while not cancel and path[last + 1] and path[last + 1].kind == "walk" and (path[last + 1].x - path[last + 1].fx) == dir do
                last += 1
            end
            local anyBuild = false
            for j = i, last do
                if path[j].build then
                    anyBuild = true
                    break
                end
            end
            if anyBuild then
                -- perlu block: taruh block di depan, lalu melangkah
                ok = true
                for j = i, last do
                    local st = path[j]
                    if st.build and not realSupport(st.x, st.y) then
                        setMoveStatus(("Taruh block pijakan (%d,%d)"):format(st.x, st.y + 1))
                        if not placeScaffold(st.x, st.y + 1) or not waitAuto(120) then
                            ok = false
                            break
                        end
                    end
                    if not execWalk(st.x, st.y) then
                        ok = false
                        break
                    end
                end
            else
                setMoveStatus(("Jalan ke (%d,%d)"):format(path[last].x, path[last].y))
                ok = execWalk(path[last].x, path[last].y)
            end
        elseif e.kind == "pillar" then
            setMoveStatus(("Naik pakai block ke (%d,%d)"):format(e.x, e.y))
            ok = execPillar(e)
        elseif e.kind == "fall" then
            setMoveStatus(("Turun ke (%d,%d)"):format(e.x, e.y))
            ok = execFall(e)
        elseif e.kind == "jump" then
            setMoveStatus(("Lompat ke (%d,%d)"):format(e.x, e.y))
            ok = execJump(e)
        elseif e.kind == "gap" then
            setMoveStatus(("Lompati lubang ke (%d,%d)"):format(e.x, e.y))
            ok = execGap(e)
        elseif e.kind == "stair" then
            setMoveStatus(("Naik tangga ke (%d,%d)"):format(e.x, e.y))
            ok = Move.execStair(e)
        end
        releaseInput()
        if cancel and cancel() then return false, "cancelled" end
        if not ok then
            -- hindari jalur ini sementara (tangga cuma sebentar, supaya tidak memutar jauh ke tangga lain)
            BadEdge[e.key] = os.clock() + ((e.kind == "stair") and 5 or 20)
            return false
        end
        i = last + 1
    end
    return true
end

-- Cari jalan ke grup target, lalu jalan ke sana
local function travelGroup(sx, sy, group, R, useBlock, skipTbl, failTbl)
    local w = Refs.World
    local goals = {}
    goals.maxY = group.maxY
    goals.los = group.los
    for _, t in ipairs(group) do goals[t.idx] = true end
    local first = group[1]
    setMoveStatus(("Cari jalan A* ke (%d,%d)"):format(first.x, first.y))
    local path, exhausted, closed = astar(sx, sy, goals, first.x, first.y, R, useBlock)
    if group.cancel and group.cancel() then releaseInput(); return false, "cancelled" end
    if path then
        if #path == 0 then
            for _, t in ipairs(group) do skipTile(skipTbl, t.idx, 20) end
        else
            local ok, why = followPath(path, group.cancel)
            if why == "cancelled" then return false, why end
            if not ok then
                failTbl[first.idx] = (failTbl[first.idx] or 0) + 1
                if failTbl[first.idx] >= 3 then
                    for _, t in ipairs(group) do skipTile(skipTbl, t.idx, 40) end
                end
            end
        end
        releaseInput()
        return true
    end
    -- tidak ada jalan ke grup ini
    for _, t in ipairs(group) do skipTile(skipTbl, t.idx, exhausted and 60 or 30) end
    if exhausted and w then storeReach(sy * w.w + sx, R, useBlock, closed) end
    releaseInput()
    return false
end

-- ---------- Datangi drop yang belum terambil ----------
-- Hasil panen kadang jatuh di luar jangkauan collect. Drop dicari dari daftar drop game
-- (sama seperti Growscan), lalu karakter jalan mendekat (A*, tanpa pijakan) sampai drop
-- itu benar-benar terambil. Drop yang tidak ada jalannya dilewati sebentar.
-- Ambil drop di tile kerja dengan sentuhan badan (Auto Farm, Pabrik, bibit Bangun Lahan), tanpa remote.
-- Aturan game: drop terpungut kalau jaraknya < 0.6 tile dari tengah badan (mendatar) dan setinggi badan.
--   - tile sebaris (kiri / kanan, sampai 3 tile): disusuri sampai tile terjauh tiap sisi
--   - tile baris atas (kiri, tengah, kanan): berdiri di bawahnya lalu lompat kecil (tap); selama di udara
--     geser ke tile atas berikutnya yang masih ada drop-nya (bisa kena 2 sekaligus)
-- lalu balik lagi ke posisi kerja (hx, hy). Hasil: true = sudah balik ke posisi kerja.
function Drops.touchAll(tiles, hx, hy, live)
    local world = Refs.World
    live = live or function() return alive() end
    local function valid() return alive() and live() and Refs.World == world end
    local list = Drops.list
    if not list or not OrigIsDown then return false end
    local function dropsAt(t)
        for _, d in ipairs(Drops.snapshot(list)) do
            if canTry(d, os.clock()) and Drops.room(d.id) ~= 0
                and not d.taking and inTile(t, d.x, d.y) then
                return true
            end
        end
        return false
    end
    local has = {}
    for _, t in ipairs(tiles) do
        if not solidAt(t.x, t.y) and dropsAt(t) then has[#has + 1] = t end
    end
    if #has == 0 then return false end
    local s0 = playerState()
    if not s0 or s0.dead or not s0.grounded then return false end
    local function ground(c) return openAt(c, hy) and realSupport(c, hy) end
    local function walkable(a, b)
        local st = (b >= a) and 1 or -1
        for c = a, b, st do
            if not ground(c) then return false end
        end
        return true
    end
    local was = AutoInput.active
    AutoInput.active = true
    local function moveTo(cx, maxT)
        local t0 = os.clock()
        while valid() and os.clock() - t0 < (maxT or 1.2) do
            task.wait()
            local c = playerState()
            if not c or c.dead then break end
            steerX(c, cx, 0.1)
            if c.grounded and abs(c.x - cx) <= 0.15 and abs(c.vx or 0) < 1.5 then
                AutoInput.left, AutoInput.right = false, false
                return true
            end
        end
        AutoInput.left, AutoInput.right = false, false
        return false
    end
    -- lompat kecil (tap = naik +-1.4 tile, tidak sampai naik ke atas baris block), di udara geser ke toX
    local function hop(toX)
        AutoInput.left, AutoInput.right = false, false
        local c0 = playerState()
        if not c0 then return end
        local y0 = c0.y
        AutoInput.jump = true
        local t0, air = os.clock(), false
        while valid() and os.clock() - t0 < 1.4 do
            task.wait()
            local c = playerState()
            if not c or c.dead then break end
            if not c.grounded then
                air = true
                AutoInput.jump = false -- tap: lepas begitu lepas dari tanah
            end
            if toX and air and c.y <= y0 - 0.25 then steerX(c, toX, 0.1) else AutoInput.left, AutoInput.right = false, false end
            if air and c.grounded then break end
            if not air and os.clock() - t0 > 0.35 then break end
        end
        AutoInput.jump, AutoInput.left, AutoInput.right = false, false, false
    end
    -- baris badan: susuri sampai tile terjauh tiap sisi
    local lo, hi = hx, hx
    for _, t in ipairs(has) do
        if t.y == hy and abs(t.x - hx) <= 4 then
            if t.x < lo then lo = t.x end
            if t.x > hi then hi = t.x end
        end
    end
    if lo < hx and walkable(hx - 1, lo) then moveTo(lo + 0.5) end
    if hi > hx and walkable(hx + 1, hi) then moveTo(hi + 0.5) end
    -- baris atas: lompat di bawah tile yang masih ada drop-nya (maks 4 lompatan)
    for _ = 1, 4 do
        local cs = playerState()
        if not cs or not valid() then break end
        local cur = floor(cs.x)
        local cols = {}
        for _, t in ipairs(has) do
            if t.y == hy - 1 and abs(t.x - hx) <= 3 and ground(t.x) and walkable(cur, t.x)
                and not solidAt(t.x, t.y) and dropsAt(t) then
                cols[#cols + 1] = t.x
            end
        end
        if #cols == 0 then break end
        table.sort(cols, function(p, q) return abs(p - cur) < abs(q - cur) end)
        local a = cols[1]
        if a ~= cur then moveTo(a + 0.5) end
        hop(cols[2] and (cols[2] + 0.5) or nil) -- sambil geser ke tile berikutnya
    end
    -- balik ke posisi kerja
    local ok = valid() and moveTo(hx + 0.5, 2)
    AutoInput.left, AutoInput.right, AutoInput.jump = false, false, false
    AutoInput.active = was
    waitNearDrops(0.2)
    return ok, true -- nilai kedua menandakan collect benar-benar mencoba bergerak
end

-- Items denied by the collector (full inventory, unarmed, cooldown, pending)
-- still occupy the tile and still suppress seed/block rewards when broken.
function Drops.tileReady(t)
    if not Drops.list then return false, "Daftar drop belum terbaca; jeda break" end
    for _, d in ipairs(Drops.snapshot()) do
        if d.n > 0 and not d.display and inTile(t, d.x, d.y) then return false, d end
    end
    return true
end

function Drops.blockReason(d)
    if type(d) ~= "table" then return tostring(d or "Menunggu tile bersih") end
    if Drops.room(d.id) == 0 then return "Tas penuh: " .. itemName(d.id) .. "; jeda break" end
    if d.armed == false and d.id ~= 112 then return "Item di tile belum boleh diambil; jeda break" end
    if d.pending or d.taking then return "Menunggu konfirmasi collect sebelum break" end
    return "Masih ada " .. itemName(d.id) .. " di tile; collect dahulu"
end

function Drops.workTiles(tiles)
    local out, seen, w = {}, {}, Refs.World
    if not w then return out end
    for _, t in ipairs(tiles) do
        for y = math.max(0, t.y - 1), math.min(w.h - 1, t.y + 1) do
            for x = math.max(0, t.x - 1), math.min(w.w - 1, t.x + 1) do
                local key = x .. "," .. y
                if not seen[key] then out[#out + 1], seen[key] = { x = x, y = y }, true end
            end
        end
    end
    return out
end

function Drops.visitForWork(d, hx, hy, live)
    local world, was, untilAt = Refs.World, AutoInput.active, os.clock() + 5
    Move.WorkCollect, AutoInput.active = true, true
    local ok, err = pcall(function()
        Move.visitDrop(d, function() return not live() or os.clock() >= untilAt end)
        if live() and Refs.World == world then
            if not Auto.walkTo(hx, hy, 8, function() return not live() end) then
                error("Gagal kembali ke posisi farm setelah collect", 0)
            end
        end
    end)
    Move.WorkCollect = false
    releaseInput()
    AutoInput.active = was and live() and Refs.World == world
    return ok, err
end

function Drops.prepareWork(tiles, hx, hy, live, options)
    options = options or {}
    local world, was = Drops.bindWorld(), AutoInput.active
    Drops.WorkBusy = true
    local ok, safe, reason = pcall(function()
        if not world or not live() then return {}, "Collect dibatalkan" end
        if not Drops.list then findDropRefs() end
        if not Drops.list then return {}, "Daftar drop belum terbaca; tekan Hubungkan ke game" end
        local collect = options.collect or State.AutoCollect or State.Override ~= nil
        local nearby = Drops.workTiles(tiles)
        Drops.waitSpawn(nearby)
        if not live() then return {}, "Collect dibatalkan" end
        if collect then
            if State.CollectMode == "Remote" then
                local untilAt = os.clock() + 1.5
                repeat
                    local queued = 0
                    local s = playerState()
                    if not s or s.dead or not live() then break end
                    for _, d in ipairs(Drops.snapshot()) do
                        if queued >= 4 or Drops.pool().busy >= 4 then break end
                        if canTry(d, os.clock()) then
                            local hit = false
                            for _, t in ipairs(nearby) do if inTile(t, d.x, d.y) then hit = true; break end end
                            local R = (State.CollectRadius or 3) + 0.2
                            if hit and math.abs(d.x - s.x) <= R and math.abs(d.y - (s.y - 0.475)) <= R then
                                queued = queued + 1
                                task.spawn(takeDrop, d)
                            end
                        end
                    end
                    local clear = true
                    for _, t in ipairs(tiles) do if not Drops.tileReady(t) then clear = false; break end end
                    if clear and Drops.pool().busy == 0 then break end
                    task.wait(0.05)
                until not live() or os.clock() >= untilAt
            else
                local returned, attempted = Drops.touchAll(nearby, hx, hy, live)
                if not live() then return {}, "Collect dibatalkan" end
                local s = playerState()
                if attempted and (not returned or not s
                    or math.abs(s.x - (hx + 0.5)) > 0.3 or floor(s.y - 0.475) ~= hy) then
                    return {}, "Gagal kembali ke posisi farm setelah collect"
                end
                -- Native A* handles a remaining open drop below/above the sweep.
                -- Make only one bounded visit, then return to the same farm anchor.
                for _, t in ipairs(tiles) do
                    local clear, d = Drops.tileReady(t)
                    if not clear and type(d) == "table" and canTry(d, os.clock())
                        and Drops.room(d.id) ~= 0 and not solidAt(floor(d.x), floor(d.y)) then
                        local visited, why = Drops.visitForWork(d, hx, hy, live)
                        if not visited then return {}, tostring(why) end
                        break
                    end
                end
            end
        end
        if not live() or Refs.World ~= world then return {}, "Collect dibatalkan" end
        local seed = options.seed or (farmBlock() and Auto.seedOfBlock(farmBlock()))
        if seed and Drops.room(seed) == 0 then
            return {}, "Tas seed penuh; menunggu auto drop / ruang inventori"
        end
        local out, why = {}, nil
        for _, t in ipairs(tiles) do
            local clear, blocker = Drops.tileReady(t)
            if clear then out[#out + 1] = t else why = why or Drops.blockReason(blocker) end
        end
        return out, why
    end)
    Drops.WorkBusy, Move.WorkCollect = false, false
    releaseInput()
    AutoInput.active = was and live() and Refs.World == world
    if not ok then return {}, "Collect gagal: " .. tostring(safe) end
    return safe, reason
end

function Drops.touch(t, hx, hy)
    return Drops.touchAll({ t }, hx, hy)
end

-- Tile yang barusan pecah: drop-nya datang dari server (sesuai ping). Tunggu sampai drop baru
-- muncul di tile itu (atau batas waktu), supaya tidak keburu ketimpa block baru / tidak tersentuh.
function Drops.waitSpawn(tiles)
    local ping = 0.1
    pcall(function() ping = LocalPlayer:GetNetworkPing() end)
    local limit = math.clamp(0.7 + 4 * ping, 0.9, 2)
    local newest = nil
    for _, t in ipairs(tiles) do
        local b = Drops.brokeAt[t.x .. "," .. t.y]
        if b and os.clock() - b < limit and (not newest or b > newest) then newest = b end
    end
    if not newest then return end
    local list = Drops.list
    while os.clock() - newest < limit and alive() do
        if list then
            for _, d in ipairs(Drops.snapshot(list)) do
                if type(d) == "table" and type(d.x) == "number" and (d.born or 0) >= newest then
                    for _, t in ipairs(tiles) do
                        if inTile(t, d.x, d.y) then
                            task.wait(0.05) -- drop lain dari pecahan yang sama
                            return
                        end
                    end
                end
            end
        end
        task.wait()
    end
end

-- Datangi 1 drop sampai terambil (berdiri di tile drop-nya; kalau tile itu tidak bisa dipijak,
-- misal lubang tangga: berdiri tepat di bawahnya lalu lompat sekali). Hasil: true = terambil.
function Move.visitDrop(d, cancel)
    if cancel and cancel() then return false, "cancelled" end
    local w = Refs.World
    local s = playerState()
    if not w or not s then return false, "nopath" end
    local W = w.w
    local tx, ty = floor(d.x), floor(d.y)
    if solidAt(tx, ty) then return false, "nopath" end -- terkubur di dalam block: tidak bisa disentuh
    local sx, sy = startNode(s)
    local goal = { [ty * W + tx] = true }
    local path = astar(sx, sy, goal, tx, ty, 0.5, false)
    if not path and ty + 1 < w.h then
        path = astar(sx, sy, { [(ty + 1) * W + tx] = true }, tx, ty + 1, 0.5, false)
    end
    if not path then path = astar(sx, sy, goal, tx, ty, 1.2, false) end
    if not path then return false, "nopath" end
    if cancel and cancel() then return false, "cancelled" end
    if #path > 0 then
        local ok, why = followPath(path, cancel)
        releaseInput()
        if not ok then return false, why == "cancelled" and "cancelled" or "nopath" end
    end
    local ping = 0.1
    pcall(function() ping = LocalPlayer:GetNetworkPing() end)
    waitNearDrops(math.clamp(0.6 + 3 * ping, 1, 2.5))
    if cancel and cancel() then return false, "cancelled" end
    local function left() return (d.n or 0) > 0 and Drops.key(Drops.list, d) ~= nil end
    local cur = playerState()
    if left() and cur and cur.grounded and abs(d.x - cur.x) <= 0.9 and d.y < cur.y - 0.9 and d.y > cur.y - 2.6 then
        -- drop di atas kepala: lompat sekali supaya kena badan
        AutoInput.active = true
        AutoInput.jump = true
        task.wait(0.25)
        AutoInput.jump = false
        local t0 = os.clock()
        repeat
            task.wait(0.05)
            local c = playerState()
        until not c or c.grounded or os.clock() - t0 > 1.5
        waitNearDrops(0.5)
    end
    if left() then return false, "left" end
    return true
end

-- Susuri 1 baris (tile badan ry) dari kolom xa ke xb tanpa berhenti di tiap drop:
-- drop di jalan terambil sambil lewat, sama seperti main manual.
function Move.walkRow(ry, xa, xb)
    local w = Refs.World
    if not w then return false end
    for _, tx in ipairs({ xa, xb }) do
        local s = playerState()
        if not s or s.dead then return false end
        local sx, sy = startNode(s)
        if not (sx == tx and sy == ry) then
            local goal = { [ry * w.w + tx] = true }
            local path = astar(sx, sy, goal, tx, ry, 0.5, false) or astar(sx, sy, goal, tx, ry, 1.2, false)
            if not path then
                releaseInput()
                return false
            end
            if #path > 0 and not followPath(path) then
                releaseInput()
                return false
            end
        end
    end
    releaseInput()
    return true
end

-- Ambil drop yang belum terambil, PER BARIS (seperti main manual):
--   pilih drop terdekat (baris sendiri didahulukan), lalu susuri baris itu dari ujung terdekat
--   ke ujung lainnya tanpa berhenti. Yang masih tertinggal (mis. di lubang tangga) baru didatangi
--   satu-satu, dan yang tetap tidak terambil tidak dicoba lagi sebentar.
-- filter(d) = true: drop ini boleh diambil (nil = semua). maxSec = batas waktu (20 dtk).
Move.FetchFail = {}
function Move.fetchDrops(live, maxDist, filter, maxSec)
    local list = Drops.list
    local w = Refs.World
    if not list or not w then return 0 end
    maxDist = maxDist or 8
    local got, t0 = 0, os.clock()
    local function want(d, now)
        if not (canTry(d, now) and d.id) then return false end
        if Move.FetchFail[d.uid] and now < Move.FetchFail[d.uid] then return false end
        if solidAt(floor(d.x), floor(d.y)) then -- terkubur di dalam block: tidak bisa disentuh
            Move.FetchFail[d.uid] = now + 300
            return false
        end
        local z = Pabrik.Zone
        if z and not Move.NoZone and z.world == rawget(w, "name") and abs(d.x - z.x) <= 2.5 and abs(d.y - z.y) <= 2.5 then
            return false
        end
        if filter and not filter(d) then return false end
        if d.id ~= 112 and Refs.Inv then -- inventori penuh: tidak usah diambil
            local okr, r = pcall(function() return Refs.Inv:room(d.id) end)
            if okr and type(r) == "number" and r <= 0 then return false end
        end
        return true
    end
    while live() and alive() and os.clock() - t0 < (maxSec or 20) do
        local s = playerState()
        if not s or s.dead then break end
        if not s.grounded then
            task.wait(0.05)
            continue
        end
        local cx, cy = s.x, s.y - 0.475
        local now = os.clock()
        local best, bd = nil, nil
        for _, d in ipairs(Drops.snapshot(list)) do
            if want(d, now) then
                local dx, dy = d.x - cx, d.y - cy
                if abs(dx) <= maxDist and abs(dy) <= maxDist and (abs(dx) >= 0.6 or abs(dy) >= 0.75) then
                    local dd = dx * dx + 9 * dy * dy -- baris sendiri didahulukan
                    if not bd or dd < bd then best, bd = d, dd end
                end
            end
        end
        if not best then break end
        local ry = floor(best.y)
        if best.x < 0 or ry < 0 or best.x >= w.w or ry >= w.h then
            Move.FetchFail[best.uid] = now + 30
        else
            -- semua drop di baris itu: susuri dari ujung terdekat ke ujung lainnya
            local inRow, lo, hi = {}, best.x, best.x
            for _, d in ipairs(Drops.snapshot(list)) do
                if floor(d.y) == ry and abs(d.x - cx) <= maxDist and want(d, now) then
                    inRow[#inRow + 1] = d
                    if d.x < lo then lo = d.x end
                    if d.x > hi then hi = d.x end
                end
            end
            local xa, xb = floor(lo), floor(hi)
            if abs(hi - cx) < abs(lo - cx) then xa, xb = xb, xa end
            setMoveStatus(("Ambil drop baris y %d (x %d-%d)"):format(ry, math.min(xa, xb), math.max(xa, xb)))
            local ok = Move.walkRow(ry, xa, xb)
            -- pungutan dikirim ke server: tunggu balasannya (ping) sebelum menilai drop tertinggal
            local ping = 0.1
            pcall(function() ping = LocalPlayer:GetNetworkPing() end)
            local tw = os.clock()
            repeat
                task.wait(0.05)
                local busy = false
                for _, d in ipairs(inRow) do
                    if d.taking then
                        busy = true
                        break
                    end
                end
            until not busy or os.clock() - tw > math.clamp(0.3 + 3 * ping, 0.5, 2.5)
            got += 1
            Move.FetchTry = Move.FetchTry or {}
            for _, d in ipairs(inRow) do
                if (d.n or 0) > 0 and Drops.key(list, d) ~= nil then
                    local okv, why = false, "nopath"
                    if ok then okv, why = Move.visitDrop(d) end
                    if not okv then
                        local tries = (Move.FetchTry[d.uid] or 0) + 1
                        Move.FetchTry[d.uid] = tries
                        if why == "left" and tries < 4 then
                            Move.FetchFail[d.uid] = os.clock() + 1.5 -- sudah didatangi (balasan server telat / sisa sebagian): coba lagi sebentar lagi
                        else
                            Move.FetchFail[d.uid] = os.clock() + 30 -- tidak ada jalan / tetap tidak terambil
                        end
                    else
                        Move.FetchTry[d.uid] = nil
                    end
                end
            end
        end
    end
    releaseInput()
    return got
end

local function autoBegin()
    AutoInput.active = true
    releaseInput()
    Reach = nil
    if Misc.Ghost then
        setGhost(false) -- fly dimatikan (kena rollback)
        if UI.GhostToggle then pcall(function() UI.GhostToggle:Set(false) end) end
    end
end

local function autoEnd()
    if Clear.Running or Farmer.Running or Splice.Roaming or Pabrik.Running or Build.Running or Move.Homing
        or Vend.Running or Move.WorkCollect or Build.Clearing or Build.Putting or Build.Breaking then
        return
    end
    AutoInput.active = false
    releaseInput()
end

local function blockText(useBlock, id)
    if not useBlock then return "mati" end
    if not id then return "belum dipilih" end
    local n = invCount(id)
    return itemName(id) .. " x" .. n .. (n <= 0 and " (habis)" or "")
end

---------------------------------------------------------------------
-- CLEAR WORLD: bersihkan dari baris atas ke bawah, 2 baris sekali sapu
---------------------------------------------------------------------
-- Boleh dipecah? (lock, vending, display tidak disentuh)
local function clearCanBreak(id)
    if not id or id == 0 then return false end
    local it = ItemDB[id]
    if not it then return false end
    if it.lock or it.area or it.guildLock or it.vend or it.display then return false end
    local h = (it.kind == "seed") and 20 or it.hits
    if type(h) == "number" and h > 0 then return true end
    local w = Refs.World
    return (it.staffHits and w and w.areas and w.areas.staff) and true or false
end

-- Layer yang dipecah: fg dulu, lalu bg
local function clearLayerAt(x, y)
    local w = Refs.World
    local sp = w and w.spawn
    if sp ~= nil and (typeof(sp) == "Vector2" or type(sp) == "table") and x == sp.X and y == sp.Y then
        return nil
    end
    local fg = tileAt("fg", x, y)
    if fg == nil then return nil end
    if fg ~= 0 then
        if clearCanBreak(fg) then return "fg", fg end
        return nil -- fg tidak bisa dipecah, bg juga tidak
    end
    if Clear.IncludeBg then
        local bg = tileAt("bg", x, y)
        if bg and bg ~= 0 and clearCanBreak(bg) then return "bg", bg end
    end
    return nil
end

-- Cari baris paling atas yang masih ada block
local function scanTopRow()
    local w = Refs.World
    local W, H = w.w, w.h
    local now = os.clock()
    for y = 0, H - 1 do
        local frow, brow = w.fg[y], w.bg[y]
        for x = 0, W - 1 do
            local fid = frow and frow[x] or 0
            local bid = brow and brow[x] or 0
            if (fid ~= 0 or (Clear.IncludeBg and bid ~= 0)) and clearLayerAt(x, y)
                and not skipped(Clear.Skip, y * W + x, now) then
                return y
            end
        end
    end
    return nil
end

local function countRemaining()
    local w = Refs.World
    if not w then return -1 end
    local W, H = w.w, w.h
    local n, scanned = 0, 0
    for y = 0, H - 1 do
        local frow, brow = w.fg[y], w.bg[y]
        for x = 0, W - 1 do
            local fid = frow and frow[x] or 0
            local bid = brow and brow[x] or 0
            if (fid ~= 0 or (Clear.IncludeBg and bid ~= 0)) and clearLayerAt(x, y) then n += 1 end
        end
        scanned += W
        if scanned >= 8000 then
            scanned = 0
            task.wait()
        end
    end
    return n
end

-- Arah sapu. Zig-zag: arah dipilih sekali per baris (dari ujung terdekat),
-- lalu dipegang sampai baris selesai supaya tidak bolak-balik.
local function bandDir(topRow, s)
    if Clear.Sweep ~= "Zig-zag" then return 1 end
    if Clear.DirRow == topRow and Clear.Dir then return Clear.Dir end
    local w = Refs.World
    local now = os.clock()
    local minX, maxX
    for y = topRow, math.min(topRow + 1, w.h - 1) do
        for x = 0, w.w - 1 do
            if clearLayerAt(x, y) and not skipped(Clear.Skip, y * w.w + x, now) then
                if not minX or x < minX then minX = x end
                if not maxX or x > maxX then maxX = x end
            end
        end
    end
    local dir = 1
    if minX and maxX and abs(s.x - maxX) < abs(s.x - minX) then dir = -1 end
    Clear.DirRow, Clear.Dir = topRow, dir
    return dir
end

-- Semua target di baris ini, urut sesuai arah sapu.
-- Tile yang tidak terjangkau langsung dilewati.
local function bandTargets(top, bottom, dir, filter)
    local w = Refs.World
    local W = w.w
    local list = {}
    local now = os.clock()
    for y = top, math.min(bottom, w.h - 1) do
        for x = 0, W - 1 do
            local idx = y * W + x
            if clearLayerAt(x, y) and not skipped(Clear.Skip, idx, now) then
                if filter and not filter[idx] then
                    skipTile(Clear.Skip, idx, 60) -- di seberang jurang / tidak ada jalan
                elseif canWorkAt(x, y) then
                    list[#list + 1] = { x = x, y = y, idx = idx }
                else
                    skipTile(Clear.Skip, idx, 300) -- tidak ada izin
                end
            end
        end
    end
    table.sort(list, function(a, b)
        if a.x ~= b.x then return a.x * dir < b.x * dir end
        return a.y < b.y
    end)
    return list
end

-- Tile yang bisa dipukul dari sini. Pijakan kaki dipecah paling akhir.
local function clearInReach(s, bottom, dir)
    local w = Refs.World
    local W = w.w
    local R = punchReach() - 0.08
    local cx, cy = s.x, s.y - 0.475
    local footRow = floor(s.y + 0.01)
    local colA, colB = floor(s.x - 0.3), floor(s.x + 0.3 - 0.0001)
    local now = os.clock()
    local list = {}
    for ty = math.max(0, floor(cy - R - 0.5)), math.min(floor(cy + R + 0.5), bottom, w.h - 1) do
        for tx = math.max(0, floor(cx - R - 0.5)), math.min(floor(cx + R + 0.5), W - 1) do
            if stateReaches(s, tx, ty, R) then
                local idx = ty * W + tx
                if not skipped(Clear.Skip, idx, now) and clearLayerAt(tx, ty) then
                    if canWorkAt(tx, ty) then
                        list[#list + 1] = {
                            x = tx, y = ty, idx = idx,
                            support = (ty == footRow and tx >= colA and tx <= colB),
                        }
                    else
                        skipTile(Clear.Skip, idx, 300)
                    end
                end
            end
        end
    end
    table.sort(list, function(a, b)
        if a.support ~= b.support then return not a.support end
        if a.x ~= b.x then return a.x * dir < b.x * dir end
        return a.y < b.y
    end)
    return list
end

-- Kalau pijakan dipecah, jatuh berapa tile? (nil = jatuh ke lava/duri)
local function fallAfterBreak(s, x, footRow)
    local colA, colB = floor(s.x - 0.3), floor(s.x + 0.3 - 0.0001)
    for c = colA, colB do
        if c ~= x and (solidAt(c, footRow) or platformAt(c, footRow)) then return 0 end -- masih menapak kolom lain
    end
    local w = Refs.World
    for y = footRow + 1, math.min(w.h - 1, footRow + 60) do
        if hazardAt(x, y) then return nil end
        if solidAt(x, y) or platformAt(x, y) then return y - footRow end
    end
    return 60
end

-- Pukul satu tile sampai bersih (fg lalu bg)
local function clearBreakTile(t)
    local x, y, idx = t.x, t.y, t.idx
    local layer, id = clearLayerAt(x, y)
    if not layer then return end
    local hits, maxHits = 0, hitsNeeded(id) * 3 + 6
    while Clear.Running and alive() do
        layer, id = clearLayerAt(x, y)
        if not layer then return end
        local r = tryBreak(x, y, Clear.IncludeBg)
        if r == nil then
            skipTile(Clear.Skip, idx, 60)
            return
        end
        if r == "broke" then
            Clear.Broken += 1
            Clear.Status = "Pecah " .. itemName(id) .. " (" .. x .. "," .. y .. ")"
            BreakTimes[idx] = (BreakTimes[idx] or 0) + 1
            if BreakTimes[idx] > 6 then -- server terus mengembalikan tile ini
                skipTile(Clear.Skip, idx, 120)
                return
            end
            hits = 0
            local _, nid = clearLayerAt(x, y)
            if nid then maxHits = hitsNeeded(nid) * 3 + 6 end
        else
            hits += 1
            Clear.Status = "Pukul " .. itemName(id) .. " (" .. x .. "," .. y .. ")"
            if hits > maxHits then
                skipTile(Clear.Skip, idx, 45)
                return
            end
        end
        if not waitAuto(State.BreakMs) then return end
        if r == "broke" then
            local s = playerState()
            if not s or not s.grounded then return end -- jatuh, cek ulang posisi
        end
    end
end

local function clearBreakList(list, s0)
    local footY = floor(s0.y - 0.475)
    local R = punchReach() - 0.08
    local done = 0
    for _, t in ipairs(list) do
        if not Clear.Running or not alive() then break end
        local s = playerState()
        if not s or s.dead or not stateReaches(s, t.x, t.y, R) then break end
        if not s.grounded or floor(s.y - 0.475) ~= footY then break end
        local skipIt = false
        if t.support then
            local d = fallAfterBreak(s, t.x, floor(s.y + 0.01))
            if d == nil then
                skipIt = true
                Clear.Status = ("Lewati (%d,%d): di bawahnya berbahaya"):format(t.x, t.y)
            elseif d > 3 then
                -- di bawahnya jurang: pecah nanti dari samping
                skipIt = true
                Clear.Status = ("Lewati pijakan (%d,%d): di bawahnya jurang"):format(t.x, t.y)
            end
        end
        if skipIt then
            skipTile(Clear.Skip, t.idx, 20)
        else
            clearBreakTile(t)
            done += 1
        end
    end
    return done
end

local lastClearText = nil
local function updateClearStatus()
    if not UI.ClearStatus or not UI.visible("Clear World") then return end
    local txt = "Status   : " .. (Clear.Running and "JALAN" or "BERHENTI")
        .. "\nBaris    : " .. (Clear.TopRow >= 0 and (Clear.TopRow .. "-" .. (Clear.TopRow + 1)) or "-")
        .. "  | arah: " .. ((Clear.Dir == -1 and Clear.Sweep == "Zig-zag") and "kanan→kiri" or "kiri→kanan")
        .. "\nDipecah  : " .. Clear.Broken .. "  | collect: " .. State.Collected
        .. "\nSisa     : " .. (Clear.Remaining >= 0 and tostring(Clear.Remaining) or "-")
        .. "  | dilewati: " .. skippedCount(Clear.Skip)
        .. "\nPijakan  : " .. blockText(Clear.UseBlock, Clear.ScaffoldId) .. "  | dipasang: " .. Move.Placed
        .. "\nAksi     : " .. Clear.Status
    if txt == lastClearText then return end
    lastClearText = txt
    task.defer(function()
        pcall(function() UI.ClearStatus:SetDesc(txt) end)
    end)
end

local function clearLoop()
    local idle, lastUi, lastCount = 0, 0, -10
    while Clear.Running and alive() do
        task.wait()
        local now = os.clock()
        if now - lastCount > 3 then
            lastCount = now
            Clear.Remaining = countRemaining()
            if not Clear.Running or not alive() then break end
        end
        if now - lastUi > 0.5 then
            lastUi = now
            updateClearStatus()
        end
        local w = Refs.World
        local s = playerState()
        if not w or not s or s.dead then
            releaseInput()
            Clear.Status = "Menunggu karakter / world..."
            task.wait(0.5)
            continue
        end
        if not s.grounded then
            releaseInput() -- masih di udara, tunggu mendarat
            continue
        end
        releaseInput()

        local topRow = scanTopRow()
        if not topRow then
            local remaining = countRemaining()
            Clear.Remaining = remaining
            if remaining == 0 then
                stopClear("World sudah bersih!")
                return
            end
            idle += 1
            if idle >= 3 then
                stopClear(("Selesai. Sisa %d tile tidak bisa dijangkau / dipecah"):format(remaining))
                return
            end
            Clear.Status = ("Sisa %d tile dilewati, coba ulang (%d/3)..."):format(remaining, idle)
            updateClearStatus()
            table.clear(Clear.Skip)
            table.clear(ClearFail)
            table.clear(BadEdge)
            Reach = nil
            if not waitAuto(2000) then break end
            continue
        end

        Clear.TopRow = topRow
        local bottom = topRow + 1 -- 2 baris dibersihkan dulu sebelum turun
        local dir = bandDir(topRow, s)

        -- 1) Pecahkan yang terjangkau
        local list = clearInReach(s, bottom, dir)
        if #list > 0 then
            if clearBreakList(list, s) > 0 then idle = 0 end
            continue
        end

        -- 2) Ambil drop di sekitar dengan menyusurinya (sentuhan badan), lalu jalan ke bagian berikutnya
        if Clear.Collect then
            local band0 = topRow - 1
            if Move.fetchDrops(function() return Clear.Running end, 5, function(d)
                return d.y >= band0 and d.y < bottom + 2
            end, 8) > 0 then
                continue
            end
        end
        local R = punchReach() - 0.35
        local useBlock = scaffoldId() ~= nil
        local sx, sy = startNode(s)
        local band = bandTargets(topRow, bottom, dir, reachFilter(sy * w.w + sx, R, useBlock))
        if #band > 0 then
            -- tujuan: 5 kolom berikutnya sesuai arah sapu
            local group = {}
            for _, t in ipairs(band) do
                if (t.x - band[1].x) * dir <= 4 then group[#group + 1] = t end
            end
            travelGroup(sx, sy, group, R, useBlock, Clear.Skip, ClearFail)
        end
    end
    releaseInput()
end

local function setClearVisual()
    if UI.ClearToggle then pcall(function() UI.ClearToggle:Set(Clear.Running) end) end
end

stopClear = function(reason)
    Clear.Running = false
    autoEnd()
    setClearVisual()
    Clear.Status = reason or "Dihentikan"
    if reason then
        notify("Auto Clear", reason, 5)
        if not string.find(reason, "^Dihentikan") then Hook.send("stop", "Auto Clear berhenti: " .. reason) end
    end
    updateClearStatus()
end

local function checkAutoStart()
    if Session.DoorTravel and Session.DoorTravel.Busy then return "Tunggu Teleport ID Door selesai dulu" end
    if not Refs.World then return "Data world belum ketemu. Tekan 'Hubungkan ke game'" end
    if not Refs.Punch then return "Fungsi pukul game belum ketemu. Tekan 'Hubungkan ke game'" end
    if not OrigIsDown then AutoInput.bindMenu() end
    if not OrigIsDown then return AutoInput.Error or "Kontrol gerak game belum terhubung" end
    if not playerState() then return "Kamu belum masuk world" end
    return nil
end

local function startClear()
    if Clear.Running then return end
    local err = checkAutoStart()
    if err then
        notify("Auto Clear", err, 4)
        setClearVisual()
        return
    end
    if Clear.UseBlock and (not Clear.ScaffoldId or invCount(Clear.ScaffoldId) <= 0) then
        notify("Auto Clear", "Block pijakan belum dipilih / habis: jalan tanpa block pijakan", 5)
    end
    if Splice.Running and Splice.stop then Splice.stop("Dihentikan karena Auto Clear dimulai") end
    if Pabrik.Running and Pabrik.stop then Pabrik.stop("Dihentikan karena Auto Clear dimulai") end
    if Build.Running and Build.stop then Build.stop("Dihentikan karena Auto Clear dimulai") end
    if State.Running then stopFarm("Dihentikan karena Auto Clear dimulai") end
    if Farmer.Running then stopFarmer("Dihentikan karena Auto Clear dimulai") end
    table.clear(Clear.Skip)
    table.clear(ClearFail)
    table.clear(BadEdge)
    table.clear(BreakTimes)
    Clear.Broken = 0
    Clear.Remaining = -1
    Clear.TopRow = -1
    Clear.DirRow, Clear.Dir = nil, nil
    Clear.Status = "Mulai..."
    Clear.Running = true
    autoBegin()
    setClearVisual()
    updateClearStatus()
    task.spawn(function()
        local ok, e = pcall(clearLoop)
        if not ok then
            warn("[Xoercy.net] Auto Clear error: " .. tostring(e))
            if Clear.Running then stopClear("Error: " .. tostring(e)) end
        end
    end)
end

---------------------------------------------------------------------
-- FARMER: panen pohon yang siap + tanam seed
---------------------------------------------------------------------
-- Pohon siap kalau: waktu server >= waktu tanam + lama tumbuh (sama dengan game).
-- Seed ditanam di tile kosong yang di bawahnya ada block.
local function findTreeRefs()
    Refs.Trees, Refs.TreeMode, Refs.TreeP = nil, nil, nil
    -- 1) cara utama (game v1159+): ikuti fungsi World.tileChanged -> fungsi simpan pohon.
    --    Tetap jalan walau world belum punya pohon (tabel kosong).
    local okS, foundS = pcall(function() return Auto.findTreesStruct and Auto.findTreesStruct() end)
    if okS and foundS == true then return true end
    Refs.Trees, Refs.TreeMode, Refs.TreeP = nil, nil, nil
    -- 2) game lama: handler remote WorldRemotes.TreeChanged
    local ev = WorldRemotes:FindFirstChild("TreeChanged")
    if ev and ev:IsA("RemoteEvent") and getconnections then
        local ok, conns = pcall(getconnections, ev.OnClientEvent)
        if ok and type(conns) == "table" then
            for _, c in ipairs(conns) do
                local okf, fn = pcall(function() return c.Function end)
                if okf and type(fn) == "function" then
                    for _, u in pairs(getUpvalues(fn)) do
                        if type(u) == "table" and u ~= Refs.World and rawget(u, "fg") == nil then
                            local _, v = next(u)
                            if type(v) == "table" and type(rawget(v, "p")) == "number" then
                                Refs.Trees, Refs.TreeMode, Refs.TreeP = u, "idx", "p"
                                break
                            end
                        end
                    end
                end
                if Refs.Trees then return true end
            end
        end
    end
    -- 3) cadangan: telusuri upvalue lebih dalam (butuh world yang sudah ada pohonnya)
    if Auto.findTreesDeep then pcall(Auto.findTreesDeep) end
    return Refs.Trees ~= nil
end

-- Tabel ini cocok jadi data pohon? Kosong = boleh (world tanpa pohon).
-- Isi = [y*W+x] -> { p = waktu tanam (waktu server), f = buah, s = sudah di-splice }
function Auto.treeTableOk(t)
    local w = Refs.World
    if type(t) ~= "table" or t == w or getmetatable(t) ~= nil or rawget(t, "fg") ~= nil then return false end
    local n = 0
    for k, v in pairs(t) do
        n += 1
        if n > 6 then break end
        if type(k) ~= "number" or type(v) ~= "table" or type(rawget(v, "p")) ~= "number" then return false end
        if w and type(w.w) == "number" and type(w.h) == "number" and (k < 0 or k >= w.w * w.h) then return false end
    end
    return true
end

-- Cari data pohon dari struktur kode game (tanpa getgc, tanpa remote):
--   World.tileChanged memegang (upvalue) tabel pohon + fungsi simpan pohon.
--   Fungsi simpan pohon memegang World + tabel pohon + tabel gambar pohon.
--   Tabel yang dipegang KEDUANYA = tabel pohon.
function Auto.findTreesStruct()
    local w = Refs.World
    if not w or not getUpvalues then return false end
    local roots = {}
    for _, name in ipairs({ "tileChanged", "treeChanged", "setTree" }) do
        local f = rawget(w, name)
        if type(f) == "function" then roots[#roots + 1] = f end
    end
    for _, root in ipairs(roots) do
        local ups = getUpvalues(root)
        local tset = {}
        for _, u in pairs(ups) do
            if type(u) == "table" and u ~= w then tset[u] = true end
        end
        for _, g in pairs(ups) do
            if type(g) == "function" then
                local gu = getUpvalues(g)
                local hasW, nT, shared = false, 0, {}
                for _, v in pairs(gu) do
                    if rawequal(v, w) then
                        hasW = true
                    elseif type(v) == "table" then
                        nT += 1
                        if tset[v] then shared[#shared + 1] = v end
                    end
                end
                -- fungsi simpan pohon: upvalue sedikit (World + 2 tabel), satu tabel sama dengan tileChanged
                if hasW and nT <= 3 and #shared == 1 and Auto.treeTableOk(shared[1]) then
                    Refs.Trees, Refs.TreeMode, Refs.TreeP = shared[1], "idx", "p"
                    return true
                end
            end
        end
        -- cadangan: tabel milik tileChanged yang isinya jelas data pohon
        for t in pairs(tset) do
            if next(t) ~= nil and Auto.treeTableOk(t) and Auto.treeShape(t) == "idx" then
                Refs.Trees, Refs.TreeMode, Refs.TreeP = t, "idx", "p"
                return true
            end
        end
    end
    return false
end

-- Data pohon di tile (x,y): { p = waktu tanam (waktu server), s = sudah di-splice }.
-- Bentuk tabel bisa beda tergantung versi game (lihat Auto.findTreesDeep).
function Auto.treeEntry(x, y)
    local t, w = Refs.Trees, Refs.World
    if not t or not w then return nil end
    local mode = Refs.TreeMode or "idx"
    local e
    if mode == "xy" then
        e = t[x .. "," .. y]
    elseif mode == "rows" then
        local r = t[y]
        e = type(r) == "table" and r[x] or nil
    else
        e = t[y * w.w + x]
    end
    if type(e) == "number" then return { p = e } end
    if type(e) ~= "table" then return nil end
    local pk = Refs.TreeP or "p"
    if pk ~= "p" then return { p = rawget(e, pk), s = rawget(e, "s") } end
    return e
end

-- Tabel ini data pohon? Hasil: mode ("idx" / "xy" / "rows"), nama field waktu tanam
function Auto.treeShape(t)
    local w = Refs.World
    if type(t) ~= "table" or not w or t == w or rawget(t, "fg") ~= nil then return nil end
    local W, H = w.w, w.h
    local okT, st = pcall(function() return workspace:GetServerTimeNow() end)
    if not okT then st = os.time() end
    local function timeKey(e)
        if type(e) == "number" then
            return (math.abs(e - st) < 86400 * 90) and "#" or nil
        end
        if type(e) ~= "table" then return nil end
        local pv = rawget(e, "p")
        if type(pv) == "number" and math.abs(pv - st) < 86400 * 90 then return "p" end
        for fk, fv in pairs(e) do
            if type(fv) == "number" and math.abs(fv - st) < 86400 * 90 then return fk end
        end
        return nil
    end
    local function seedAt(x, y)
        local row = w.fg[y]
        local id = row and row[x]
        local it = id and ItemDB[id]
        return it ~= nil and it.kind == "seed"
    end
    local checked, good, bad, mode, pk = 0, 0, 0, nil, nil
    for k, v in pairs(t) do
        checked += 1
        if checked > 10 then break end
        local x, y, e, m = nil, nil, nil, nil
        if type(k) == "number" and k % 1 == 0 and k >= 0 then
            if type(v) == "table" and k < H and timeKey(v) == nil then
                -- baris: t[y][x]
                local kx, ve = next(v)
                if type(kx) == "number" and kx >= 0 and kx < W then x, y, e, m = kx, k, ve, "rows" end
            elseif k < W * H then
                x, y, e, m = k % W, k // W, v, "idx"
            end
        elseif type(k) == "string" then
            local a, b = string.match(k, "^(%d+),(%d+)$")
            if a then x, y, e, m = tonumber(a), tonumber(b), v, "xy" end
        end
        if not x then return nil end
        if mode and mode ~= m then return nil end
        mode = m
        local tk = timeKey(e)
        if tk and seedAt(x, y) then
            good += 1
            pk = (tk == "#") and "p" or tk
        else
            bad += 1 -- data lama (pohon sudah dipanen) masih tersimpan: boleh sedikit
        end
    end
    if good == 0 or bad > good then return nil end
    return mode, pk
end

-- Cari data pohon lewat upvalue fungsi game (remote world, fungsi World, RunService, Net). Tanpa getgc.
function Auto.findTreesDeep()
    local w = Refs.World
    if not w or not getUpvalues then return false end
    local queue, seenF, seenT, nF = {}, {}, {}, 0
    local function addFn(fn)
        if type(fn) == "function" and not seenF[fn] then queue[#queue + 1] = fn end
    end
    local function tryTable(t)
        if seenT[t] then return false end
        seenT[t] = true
        local mode, pk = Auto.treeShape(t)
        if mode then
            Refs.Trees, Refs.TreeMode, Refs.TreeP = t, mode, pk
            return true
        end
        return false
    end
    -- 1) isi World langsung (tabel & fungsi)
    for _, v in pairs(w) do
        if type(v) == "table" then
            if tryTable(v) then return true end
        elseif type(v) == "function" then
            addFn(v)
        end
    end
    -- 2) handler remote world
    if getconnections then
        for _, ev in ipairs(WorldRemotes:GetChildren()) do
            if ev:IsA("RemoteEvent") then
                local ok, conns = pcall(getconnections, ev.OnClientEvent)
                if ok and type(conns) == "table" then
                    for _, c in ipairs(conns) do
                        local okf, fn = pcall(function() return c.Function end)
                        if okf then addFn(fn) end
                    end
                end
            end
        end
        for _, name in ipairs({ "RenderStepped", "Heartbeat", "Stepped" }) do
            local okS, sig = pcall(function() return RunService[name] end)
            local ok, conns = pcall(getconnections, sig)
            if okS and ok and type(conns) == "table" then
                for _, c in ipairs(conns) do
                    local okf, fn = pcall(function() return c.Function end)
                    if okf then addFn(fn) end
                end
            end
        end
    end
    -- 3) telusuri upvalue (maks 1500 fungsi)
    local i = 1
    while i <= #queue and nF < 1500 do
        local fn = queue[i]
        i += 1
        if not seenF[fn] then
            seenF[fn] = true
            nF += 1
            for _, u in pairs(getUpvalues(fn)) do
                if type(u) == "table" then
                    if tryTable(u) then return true end
                elseif type(u) == "function" then
                    addFn(u)
                end
            end
        end
    end
    return false
end

local function farmReach()
    return math.min(punchReach(), buildReach())
end

local function seedCount()
    return Farmer.SeedId and invCount(Farmer.SeedId) or 0
end

-- Kapan pohon ini siap panen (nil = bukan pohon)
local function treeReadyAt(x, y, id)
    if not Refs.Trees or not Refs.World then return nil end
    local it = ItemDB[id]
    if not (it and it.kind == "seed") then return nil end
    local t = Auto.treeEntry(x, y)
    if type(t) ~= "table" or type(t.p) ~= "number" then return nil end
    return t.p + (it.grow or 0)
end

-- Bisa tanam seed di sini? (seedId kosong = seed Farmer)
local function plantSpotOk(x, y, seedId)
    local w = Refs.World
    if not w or x < 0 or y < 0 or x >= w.w or y + 1 >= w.h then return false end
    if fgIdAt(x, y) ~= 0 then return false end
    local below = fgIdAt(x, y + 1)
    if below == 0 then return false end
    local it = ItemDB[below]
    if not it or it.kind == "seed" then return false end
    if not (solidAt(x, y + 1) or it.platform) then return false end
    local ok, res = pcall(function()
        if w.areas and type(w.areas.canEdit) == "function" and not w.areas.canEdit(x, y) then return false end
        if type(w.builderOk) == "function" and not w.builderOk(x, y, true) then return false end
        local sid = seedId or Farmer.SeedId
        local seed = sid and ItemDB[sid]
        if seed and type(w.needsWay) == "function" and w.needsWay(seed)
            and type(w.wayBlocked) == "function" and w.wayBlocked(x, y) then
            return false
        end
        return true
    end)
    return (not ok) or res
end

-- Mesin panen & tanam dipakai bersama oleh Farmer dan Pabrik.
-- FC = pengaturan yang sedang dipakai (seed, area, kecepatan, dll).
local FC = nil
local function farmerCfg()
    return {
        run = function() return Farmer.Running end,
        harvest = Farmer.Harvest,
        plant = Farmer.Plant and not Farmer.HarvestOnly,
        focusHarvest = Farmer.HarvestOnly == true,
        seed = Farmer.SeedId,
        skip = Farmer.Skip,
        hms = Farmer.HarvestMs,
        pms = Farmer.PlantMs,
        area = nil,      -- function(x, y): boleh panen di sini?
        plantSet = nil,  -- [idx] = true: hanya tanam di tile ini
        exclude = nil,   -- [idx] = true: jangan tanam di tile ini
        row = nil,               -- Farmer: semua baris yang masuk jangkauan
        batch = true,            -- jeda sekali per putaran, bukan per tile
        collect = Farmer.Collect, -- ambil drop panen dulu sebelum lanjut
        status = function(t) Farmer.Status = t end,
        onHarvest = function(id)
            Farmer.Harvested += 1
            if id then Farmer.Got[id] = true end
        end,
        onPlant = function() Farmer.Planted += 1 end,
    }
end

local function fcSeeds()
    return FC.seed and invCount(FC.seed) or 0
end

local function fcHarvestOk(x, y)
    return FC.harvest and (not FC.area or FC.area(x, y))
end

local function fcPlantOk(idx)
    return (not FC.plantSet or FC.plantSet[idx]) and not (FC.exclude and FC.exclude[idx])
end

local function plantSeed(x, y)
    local id = FC.seed
    if not id or invCount(id) <= 0 then return false end
    sendSetTile("fg", x, y, id)
    if Refs.Inv then pcall(function() Refs.Inv:remove(id, 1) end) end
    FC.onPlant()
    FC.status("Tanam " .. itemName(id) .. " (" .. x .. "," .. y .. ")")
    return true
end

-- Pukulan dapat dibalas setelah frame ini. Jangan beri cooldown 30 detik
-- hanya karena pohon belum hilang tepat saat fungsi pukul kembali.
function Move.harvestTree(x, y, id, R)
    for attempt = 1, 3 do
        if not FC.run() or not alive() then return false, "cancelled" end
        local s = playerState()
        if not s or not stateReaches(s, x, y, R) then return false, "range" end
        if fgIdAt(x, y) ~= id then return false, "changed" end
        local ra = treeReadyAt(x, y, id)
        if not ra or workspace:GetServerTimeNow() < ra then return false, "changed" end
        local result = tryBreak(x, y, false)
        if result == "broke" then return true end
        if result ~= "hit" then return false, "punch" end
        local untilAt = os.clock() + 0.45
        repeat
            task.wait(0.05)
            if not FC.run() or not alive() then return false, "cancelled" end
            if fgIdAt(x, y) ~= id then
                Drops.brokeAt[x .. "," .. y] = os.clock()
                State.Broken += 1
                return true
            end
        until os.clock() >= untilAt
    end
    return false, "unchanged"
end

-- Antrean Farmer memakai jangkauan pukul dan tanam masing-masing. Pabrik /
-- produksi lahan tetap memakai pengaturan baris dan fase yang sudah ada.
function Move.farmerAreaTargets(s, kind, cfg)
    local w = Refs.World
    if not w or not s then return {}, 0 end
    local harvesting = kind == "harvest"
    local R = (harvesting and punchReach() or buildReach()) - 0.08
    local cx, cy, list = s.x, s.y - 0.475, {}
    local now, st = os.clock(), workspace:GetServerTimeNow()
    for y = math.max(0, floor(cy - R - 0.5)), math.min(w.h - 1, floor(cy + R + 0.5)) do
        for x = math.max(0, floor(cx - R - 0.5)), math.min(w.w - 1, floor(cx + R + 0.5)) do
            local idx = y * w.w + x
            if stateReaches(s, x, y, R) and not skipped(cfg.skip, idx, now) then
                local id = fgIdAt(x, y)
                if harvesting and cfg.harvest and id ~= 0 and (not cfg.only or id == cfg.only)
                    and (not cfg.area or cfg.area(x, y)) then
                    local ra = treeReadyAt(x, y, id)
                    -- Fokus panen mencakup atas/bawah dan kiri/kanan. Jangan
                    -- buang pohon terjangkau hanya karena drop berada di balik lantai.
                    if ra and st >= ra and (cfg.focusHarvest or Move.los(floor(cx), floor(cy), x, y)) then
                        if canWorkAt(x, y) then
                            list[#list + 1] = { x = x, y = y, idx = idx, id = id, readyAt = ra }
                        else
                            skipTile(cfg.skip, idx, 120)
                        end
                    end
                elseif not harvesting and cfg.plant and id == 0
                    and (not cfg.plantSet or cfg.plantSet[idx])
                    and (not cfg.exclude or not cfg.exclude[idx])
                    and plantSpotOk(x, y, cfg.seed) then
                    list[#list + 1] = { x = x, y = y, idx = idx }
                end
            end
        end
    end
    table.sort(list, function(a, b)
        if harvesting and a.readyAt ~= b.readyAt then return a.readyAt < b.readyAt end
        if a.y ~= b.y then return a.y < b.y end
        return a.x < b.x
    end)
    return list, R
end

-- Kerjakan seluruh antrean dari posisi yang sama; konfirmasi balasannya bersama.
-- Fokus harvest memberi jeda tangan normal sebelum mengirim target berikutnya.
function Move.farmerArea(s)
    local cfg, w = FC, Refs.World
    local function live()
        return FC == cfg and cfg.run() and alive() and Refs.World == w
    end
    if not live() then return 0 end
    local harvest, HR = Move.farmerAreaTargets(s, "harvest", cfg)
    local harvestAt, nextPunchAt = os.clock(), os.clock()
    local done, got, planted, failed = 0, 0, 0, 0
    Farmer.BatchHarvest, Farmer.BatchPlanted = 0, 0
    local function confirmed(t)
        if t.finished then return end
        t.finished = true
        got += 1
        Farmer.BatchHarvest = got
        State.Broken += 1
        Drops.brokeAt[t.x .. "," .. t.y] = os.clock()
        cfg.onHarvest(t.id)
    end
    for round = 1, 3 do
        for _, t in ipairs(harvest) do
            if not live() then return done end
            if not t.finished then
                local cur = playerState()
                local ra = treeReadyAt(t.x, t.y, t.id)
                if t.sent and fgIdAt(t.x, t.y) ~= t.id then
                    confirmed(t)
                elseif not cur or cur.dead or not stateReaches(cur, t.x, t.y, HR)
                    or fgIdAt(t.x, t.y) ~= t.id or ra ~= t.readyAt
                    or workspace:GetServerTimeNow() < ra then
                    t.finished = true
                else
                    -- Tangan biasa tetap punya jeda. Selesaikan semua target
                    -- dari posisi ini; jangan kirim tile kedua saat pukulan pertama masih cooldown.
                    if cfg.focusHarvest and os.clock() < nextPunchAt then
                        if not waitAuto((nextPunchAt - os.clock()) * 1000) then return done end
                        if not live() then return done end
                    end
                    local punch = Refs.Punch
                    cur = playerState()
                    ra = treeReadyAt(t.x, t.y, t.id)
                    if not cur or cur.dead or not stateReaches(cur, t.x, t.y, HR)
                        or fgIdAt(t.x, t.y) ~= t.id or ra ~= t.readyAt
                        or workspace:GetServerTimeNow() < ra then
                        t.finished = true
                    else
                        local ok = type(punch) == "function"
                        if ok then
                            ok = pcall(punch, t.x, t.y, State.MutePunch or nil, nil)
                            done += 1
                            if cfg.focusHarvest then nextPunchAt = os.clock() + 0.22 end
                        end
                        if ok then
                            t.sent = true
                            if State.Visual and Anim.swing then Anim.swing(t.x, t.y, "punch") end
                            if fgIdAt(t.x, t.y) ~= t.id then confirmed(t) end
                        else
                            t.finished = true
                            failed += 1
                            skipTile(cfg.skip, t.idx, 3)
                        end
                    end
                end
            end
        end
        local untilAt = os.clock() + 0.45
        while live() do
            local pending = false
            for _, t in ipairs(harvest) do
                if t.sent and not t.finished then
                    if fgIdAt(t.x, t.y) ~= t.id then confirmed(t) else pending = true end
                end
            end
            if not pending or os.clock() >= untilAt then break end
            task.wait(0.05)
        end
        local pending = false
        for _, t in ipairs(harvest) do if not t.finished then pending = true; break end end
        if not pending then break end
    end
    if not live() then return done end
    for _, t in ipairs(harvest) do
        if not t.finished then
            failed += 1
            skipTile(cfg.skip, t.idx, 3)
        end
    end
    if #harvest > 0 then
        local rest = cfg.hms
        if cfg.focusHarvest then rest = rest - (os.clock() - harvestAt) * 1000 end
        if rest > 0 and not waitAuto(rest) then return done end
    end
    if not live() then return done end

    -- Scan ulang sesudah panen: tile yang baru kosong bisa langsung ditanam
    -- dalam putaran ini, termasuk tile di baris lain yang masih terjangkau.
    local plant, PR = Move.farmerAreaTargets(playerState(), "plant", cfg)
    for _, t in ipairs(plant) do
        if not live() then return done end
        if not cfg.seed or invCount(cfg.seed) <= 0 then break end
        local cur = playerState()
        if cur and not cur.dead and stateReaches(cur, t.x, t.y, PR)
            and plantSpotOk(t.x, t.y, cfg.seed) then
            done += 1
            if sendSetTile("fg", t.x, t.y, cfg.seed) then
                if Refs.Inv then pcall(function() Refs.Inv:remove(cfg.seed, 1) end) end
                cfg.onPlant()
                planted += 1
                Farmer.BatchPlanted = planted
            else
                failed += 1
                skipTile(cfg.skip, t.idx, 3)
            end
        end
    end
    if planted > 0 and not waitAuto(cfg.pms) then return done end
    if not live() then return done end
    if done > 0 or failed > 0 then
        cfg.status(("Area: panen %d/%d | tanam %d%s"):format(got, #harvest, planted,
            failed > 0 and (" | %d belum berhasil, dicoba lagi"):format(failed) or ""))
    end
    if got > 0 and cfg.collect then
        if cfg.focusHarvest then
            -- Collector yang sudah aktif mengambil drop dekat badan / saat
            -- melewati baris. Jangan menyisipkan perjalanan memutar mencari drop.
            task.wait(0.1)
        else
            task.wait(0.25)
            if not live() then return done end
            local cy = s.y - 0.475
            Move.fetchDrops(live, 8, function(d) return abs(d.y - cy) <= 1.6 end, 10)
        end
    end
    return done
end

-- Panen & tanam semua yang terjangkau dari sini
local function farmerWorkInReach(s)
    if FC.batch then return Move.farmerArea(s) end
    local w = Refs.World
    local W = w.w
    local R = farmReach() - 0.08
    local cx, cy = s.x, s.y - 0.475
    local now = os.clock()
    local st = workspace:GetServerTimeNow()
    local doPlant = FC.plant and fcSeeds() > 0
    local harvest, plant = {}, {}
    local bx, by = floor(s.x), floor(cy)
    for ty = math.max(0, floor(cy - R - 0.5)), math.min(floor(cy + R + 0.5), w.h - 1) do
        for tx = math.max(0, floor(cx - R - 0.5)), math.min(floor(cx + R + 0.5), W - 1) do
            if stateReaches(s, tx, ty, R) then
                local idx = ty * W + tx
                if not skipped(FC.skip, idx, now) then
                    local id = fgIdAt(tx, ty)
                    if id ~= 0 and fcHarvestOk(tx, ty) and (not FC.only or id == FC.only) then
                        local ra = treeReadyAt(tx, ty, id)
                        if ra and st >= ra and Move.los(bx, by, tx, ty) then
                            if canWorkAt(tx, ty) then
                                harvest[#harvest + 1] = { x = tx, y = ty, idx = idx, id = id, readyAt = ra }
                            else
                                skipTile(FC.skip, idx, 120)
                            end
                        end
                    elseif doPlant and id == 0 and fcPlantOk(idx) and (not FC.row or FC.row.y == ty)
                        and plantSpotOk(tx, ty, FC.seed) then
                        plant[#plant + 1] = { x = tx, y = ty, idx = idx }
                    end
                end
            end
        end
    end
    local function byX(a, b)
        if a.x ~= b.x then return a.x < b.x end
        return a.y < b.y
    end
    table.sort(harvest, function(a, b)
        if a.readyAt ~= b.readyAt then return a.readyAt < b.readyAt end
        return byX(a, b)
    end)
    table.sort(plant, byX)

    local done, got = 0, 0
    for _, t in ipairs(harvest) do
        if not FC.run() or not alive() then return done end
        local cur = playerState()
        if not cur or not stateReaches(cur, t.x, t.y, R) then break end
        local id = t.id
        local harvested, why = Move.harvestTree(t.x, t.y, id, R)
        if harvested then
            FC.onHarvest(id)
            got += 1
            FC.status("Panen " .. itemName(id) .. " (" .. t.x .. "," .. t.y .. ")")
        else
            if why == "cancelled" or why == "range" then return done end
            if why ~= "changed" then
                skipTile(FC.skip, t.idx, 3)
                FC.status(why == "punch" and "Pukul gagal; tekan Hubungkan ke game"
                    or "Panen belum dikonfirmasi game, dicoba lagi")
            end
        end
        done += 1
        if not waitAuto(FC.hms) then return done end
    end
    -- ambil hasil panen dulu sebelum pindah / tanam
    if got > 0 and FC.collect then
        FC.status("Ambil hasil panen...")
        task.wait(0.25) -- drop panen muncul sedikit terlambat
        if not FC.run() or not alive() then return done end
        -- susuri baris ini sampai drop terjauh (terambil sambil lewat, tanpa berhenti)
        if Move.fetchDrops(FC.run, 8, function(d) return abs(d.y - cy) <= 1.6 end, 10) > 0 then return done end
    end
    for _, t in ipairs(plant) do
        if not FC.run() or not alive() then return done end
        if FC.yieldHarvest and FC.yieldHarvest() then return done end
        if fcSeeds() <= 0 then break end
        local cur = playerState()
        if not cur or not stateReaches(cur, t.x, t.y, R) then return done end
        if fgIdAt(t.x, t.y) == 0 then
            if not plantSeed(t.x, t.y) then break end
            done += 1
            if not waitAuto(FC.pms) then return done end
        end
    end
    return done
end

-- Cari target + kapan pohon berikutnya siap.
--   Panen : pohon yang paling awal matang; jarak jadi pembanding kalau waktunya sama.
--   Tanam : rapi per baris. Selesaikan 1 baris dulu (baris yang sedang dikerjakan,
--           atau baris terdekat dengan karakter), dari tile paling kiri ke kanan.
local function farmerScan(px, py, maxN, filter)
    local w = Refs.World
    local W, H = w.w, w.h
    local best = {}
    local now = os.clock()
    local st = workspace:GetServerTimeNow()
    local nextReady = nil
    local function earlier(a, b)
        if FC.focusHarvest and a.d ~= b.d then return a.d < b.d end
        if a.readyAt ~= b.readyAt then return a.readyAt < b.readyAt end
        if a.d ~= b.d then return a.d < b.d end
        return a.idx < b.idx
    end
    local doPlant = FC.plant and fcSeeds() > 0
    local rows = {} -- [y] = daftar tempat tanam di baris itu
    local scanned = 0
    for y = 0, H - 1 do
        local frow, below = w.fg[y], w.fg[y + 1]
        for x = 0, W - 1 do
            local id = frow and frow[x] or 0
            if id ~= 0 then
                if fcHarvestOk(x, y) and (not FC.only or id == FC.only) then
                    local ra = treeReadyAt(x, y, id)
                    if ra and st >= ra then
                        local idx = y * W + x
                        if not skipped(FC.skip, idx, now) then
                            if not filter or filter[idx] then
                                local dx, dy = x - px, (y - py) * 1.3
                                local d = dx * dx + dy * dy
                                local target = { x = x, y = y, idx = idx, d = d, kind = "harvest", readyAt = ra }
                                if #best < maxN or earlier(target, best[#best]) then
                                    if canWorkAt(x, y) then
                                        local pos = #best + 1
                                        while pos > 1 and earlier(target, best[pos - 1]) do pos -= 1 end
                                        table.insert(best, pos, target)
                                        if #best > maxN then best[#best] = nil end
                                    else
                                        skipTile(FC.skip, idx, 120)
                                    end
                                end
                            end
                        end
                    elseif ra and (not nextReady or ra - st < nextReady) then
                        nextReady = ra - st
                    end
                end
            elseif doPlant then
                local b = below and below[x] or 0
                local idx = y * W + x
                if b ~= 0 and fcPlantOk(idx) and not skipped(FC.skip, idx, now) then
                    if not filter or filter[idx] then
                        local r = rows[y]
                        if not r then
                            r = {}
                            rows[y] = r
                        end
                        r[#r + 1] = { x = x, y = y, idx = idx, kind = "plant" }
                    end
                end
            end
        end
        scanned += W
        if scanned >= 6000 then
            scanned = 0
            task.wait()
            if not FC.run() or not alive() then break end
        end
    end
    if #best > 0 or not doPlant then return best, nextReady end

    -- tanam rapi: baris yang sedang dikerjakan dulu, lalu baris terdekat
    local lock = FC.row and FC.row.y
    local order = {}
    for y in pairs(rows) do order[#order + 1] = y end
    local function rowKey(y) return (y == lock) and -1 or math.abs(y - py) end
    table.sort(order, function(a, b)
        local ka, kb = rowKey(a), rowKey(b)
        if ka ~= kb then return ka < kb end
        return a < b
    end)
    for _, y in ipairs(order) do
        local list = rows[y]
        table.sort(list, function(a, b) return a.x < b.x end) -- dari kiri ke kanan
        for _, t in ipairs(list) do
            if plantSpotOk(t.x, t.y, FC.seed) then
                if FC.row then FC.row.y = y end
                return { t }, nextReady
            end
            skipTile(FC.skip, t.idx, 120)
        end
    end
    if FC.row then FC.row.y = nil end
    return best, nextReady
end

-- Pilih titik berdiri yang benar-benar menjangkau sedikitnya dua pohon
-- ready. Tujuan A* berupa posisi berdiri, bukan tepi jangkauan satu pohon.
function Move.farmerGroupRoute(s, cfg, targets, nearby, useBlock)
    local w = Refs.World
    if not w or not cfg.focusHarvest or #targets < 2 then return false end
    local sx, sy = startNode(s)
    local R = punchReach() - 0.08
    local dxm, dyLo, dyHi = reachOffsets(R)
    local cells, anchor = {}, nearby[1] and nearby[1].idx
    for _, t in ipairs(targets) do
        local id = fgIdAt(t.x, t.y)
        local ra = treeReadyAt(t.x, t.y, id)
        if ra and workspace:GetServerTimeNow() >= ra and not skipped(cfg.skip, t.idx) then
            for ny = math.max(0, t.y - dyHi), math.min(w.h - 2, t.y - dyLo) do
                for nx = math.max(0, t.x - dxm), math.min(w.w - 1, t.x + dxm) do
                    local idx = ny * w.w + nx
                    local c = cells[idx]
                    if not c then
                        c = { x = nx, y = ny, n = 0,
                            open = openAt(nx, ny) and (realSupport(nx, ny)
                                or (useBlock and placeOk(nx, ny + 1))) }
                        cells[idx] = c
                    end
                    if c.open and (cfg.focusHarvest or Move.los(nx, ny, t.x, t.y))
                        and stateReaches({ x = nx + 0.5, y = ny + 0.95 }, t.x, t.y, R) then
                        c.n = c.n + 1
                        if anchor == t.idx then c.anchor = true end
                    end
                end
            end
        end
    end
    local goals, best, bestD = { maxExpand = 600 }, nil, nil
    for idx, c in pairs(cells) do
        if c.n >= 2 and (not anchor or c.anchor) then
            goals[idx] = true
            local d = abs(c.x - sx) + 1.5 * abs(c.y - sy)
            local forward = not Farmer.SweepDir or (c.x - sx) * Farmer.SweepDir >= 0
            if not bestD or d < bestD or (d == bestD and (c.n > best.n
                or (c.n == best.n and forward and not best.forward))) then
                best, bestD = c, d
                c.forward = forward
            end
        end
    end
    if not best then return false end -- jangan menahan pohon tunggal tanpa pasangan yang terjangkau
    local function live() return FC == cfg and cfg.run() and alive() and Refs.World == w end
    if not live() then return false end
    cfg.status(("Cari posisi panen %d pohon dekat (%d,%d)"):format(best.n, best.x, best.y))
    local path = astar(sx, sy, goals, best.x, best.y, 0.5, useBlock)
    if not path or not live() then return false end -- upaya kelompok tidak memberi cooldown ke pohon
    local ok
    if #path == 0 then
        if abs(s.x - (sx + 0.5)) <= 0.08 then return false end
        ok = execWalk(sx, sy) -- rapatkan posisi, bukan skip seluruh kelompok selama 20 detik
    else
        ok = followPath(path, function() return not live() end)
    end
    releaseInput()
    if ok and live() then
        local cur = playerState()
        if cur and abs(cur.x - s.x) > 0.2 then Farmer.SweepDir = cur.x > s.x and 1 or -1 end
        return true
    end
    return false
end

local lastFarmerText = nil
local function updateFarmerStatus()
    local needsTrees = Farmer.Running or Pabrik.Running or Build.Running or UI.visible("Farmer")
    if needsTrees and Refs.World and not Refs.Trees and os.clock() >= (Auto.nextTreeScan or 0) then
        Auto.nextTreeScan = os.clock() + 15
        pcall(findTreeRefs)
    end
    if not UI.FarmerStatus or not UI.visible("Farmer") then return end
    local seed = Farmer.SeedId
    local txt = "Status  : " .. (Farmer.Running and "JALAN" or "BERHENTI")
        .. "\nPanen   : " .. Farmer.Harvested .. "  | tanam: " .. Farmer.Planted .. "  | collect: " .. State.Collected
        .. "\nSeed    : " .. (seed and (itemName(seed) .. " x" .. invCount(seed)) or "-")
        .. "\nMode    : " .. (Farmer.HarvestOnly and "harvest area vertikal + horizontal"
            or "aksi area sesuai Auto Harvest / Auto Plant")
        .. "\nIsi seed: " .. ((Farmer.Plant and not Farmer.HarvestOnly)
            and (Farmer.RefillStatus or "otomatis saat seed pilihan habis") or "tidak aktif saat harvest saja")
        .. "\nPohon   : " .. (Refs.Trees and "terbaca" or "TIDAK terbaca (harvest mati)")
        .. "\nKontrol : " .. AutoInput.status()
        .. "\nPijakan : " .. blockText(Farmer.UseBlock, Farmer.ScaffoldId)
        .. "\nDrop    : mati; hasil panen disimpan"
        .. "\nAksi    : " .. Farmer.Status
    if txt == lastFarmerText then return end
    lastFarmerText = txt
    task.defer(function()
        pcall(function() UI.FarmerStatus:SetDesc(txt) end)
    end)
end

-- 1 langkah mesin panen/tanam (pakai FC):
--   kerjakan yang terjangkau, atau jalan ke target terdekat.
-- Hasil: "work" | "move" | "wait" | "idle" (+ detik ke pohon siap berikutnya)
-- Tersangkut lama di udara / pinggir block (bikin karakter diam): dorong sedikit ke samping
function Move.airCheck(s)
    if s.grounded then
        Move.AirAt = nil
        return
    end
    if not Move.AirAt then
        Move.AirAt = os.clock()
    elseif os.clock() - Move.AirAt > 3 then
        Move.AirAt = nil
        local right = (s.facing or 1) < 0 -- ke arah sebaliknya
        AutoInput.active = true
        AutoInput.right, AutoInput.left = right, not right
        task.wait(0.2)
        AutoInput.right, AutoInput.left = false, false
    end
end

-- Seed pilihan habis: cari drop seed yang sama di seluruh world. Berhasil
-- hanya kalau jumlah di tas bertambah, bukan sekadar berhasil berjalan.
function Farmer.refillSeed(seed)
    local w, cfg = Refs.World, FC
    if not Farmer.Running or not Farmer.Plant or Farmer.HarvestOnly or not seed or Farmer.SeedId ~= seed
        or not w or not alive() then return "cancelled" end
    if invCount(seed) > 0 then return "ready" end
    if Refs.Inv then
        local okr, room = pcall(function() return Refs.Inv:room(seed) end)
        if okr and type(room) == "number" and room <= 0 then
            Farmer.RefillStatus = "Tas penuh untuk seed pilihan; kosongkan slot dulu"
            return "none"
        end
    end
    local now = os.clock()
    if Farmer.RefillWorld ~= w or Farmer.RefillFor ~= seed then
        Farmer.RefillWorld, Farmer.RefillFor = w, seed
        Farmer.RefillNext, Farmer.RefillSkip = 0, {}
    end
    if now < (Farmer.RefillNext or 0) then return "none" end
    Farmer.RefillNext = now + 1
    if not Drops.list then pcall(findDropRefs) end -- pencarian ringan, tanpa getgc
    if not Drops.list then
        Farmer.RefillStatus = "Daftar drop belum terbaca; tekan Hubungkan ke game"
        return "none"
    end
    local s = playerState()
    if not s or s.dead then return "cancelled" end
    local best, distance
    for _, d in ipairs(Drops.snapshot()) do
        local retryAt = Farmer.RefillSkip[d.uid]
        if d.id == seed and canTry(d, now) and (not retryAt or now >= retryAt)
            and d.x >= 0 and d.y >= 0 and d.x < w.w and d.y < w.h
            and not solidAt(floor(d.x), floor(d.y)) then
            local dx, dy = d.x - s.x, d.y - (s.y - 0.475)
            local dd = dx * dx + 4 * dy * dy
            if not distance or dd < distance then best, distance = d, dd end
        end
    end
    if not best then
        Farmer.RefillStatus = "Menunggu drop " .. itemName(seed) .. " yang bisa diambil"
        return "none"
    end
    local function live()
        return Farmer.Running and Farmer.Plant and not Farmer.HarvestOnly and Farmer.SeedId == seed
            and Refs.World == w and FC == cfg and alive()
    end
    local function cancel() return not live() or invCount(seed) > 0 end
    local function takeNearby()
        if not live() or State.CollectMode ~= "Remote" or not canTry(best, os.clock()) then return end
        local cur = playerState()
        local R = (State.CollectRadius or 3) + 0.2
        if cur and abs(best.x - cur.x) <= R and abs(best.y - (cur.y - 0.475)) <= R then
            pcall(takeDrop, best) -- seed ini saja, termasuk jika Auto Collect mati
        end
    end
    local before = invCount(seed)
    Farmer.RefillStatus = ("Ambil %s di (%d,%d)"):format(itemName(seed), floor(best.x), floor(best.y))
    Farmer.Status = Farmer.RefillStatus
    takeNearby()
    local ok = true
    if live() and invCount(seed) <= before then
        ok = pcall(Move.visitDrop, best, cancel)
    end
    releaseInput()
    if not live() then return "cancelled" end
    takeNearby()
    local untilAt = os.clock() + 0.6
    while live() and invCount(seed) <= before and best.taking and os.clock() < untilAt do
        task.wait(0.05)
    end
    if not live() then return "cancelled" end
    local got = invCount(seed) - before
    if got > 0 then
        Farmer.Refilled = (Farmer.Refilled or 0) + got
        Farmer.RefillNext = 0
        Farmer.RefillStatus = ("Terambil %d %s; lanjut tanam"):format(got, itemName(seed))
        Farmer.Status = Farmer.RefillStatus
        return "picked"
    end
    Farmer.RefillSkip[best.uid] = os.clock() + 3
    Farmer.RefillStatus = ok and "Seed belum masuk tas; coba drop lain sebentar lagi"
        or "Gagal mendatangi seed; coba drop lain sebentar lagi"
    Farmer.Status = Farmer.RefillStatus
    return "waiting"
end

local function fieldStep()
    local w = Refs.World
    local s = playerState()
    if not w or not s or s.dead then
        releaseInput()
        task.wait(0.5)
        return "wait"
    end
    if not s.grounded then
        releaseInput()
        Move.airCheck(s)
        task.wait()
        return "wait"
    end
    Move.AirAt = nil
    releaseInput()
    if FC.batch and not FC.harvest and not FC.plant then return "idle" end
    if FC.yieldHarvest and FC.yieldHarvest() then return "harvest" end
    local targets, nextReady
    if FC.focusHarvest and FC.harvest and not FC.plant then
        local cfg = FC
        local nearby = Move.farmerAreaTargets(s, "harvest", cfg)
        if #nearby < 2 then
            local sx, sy = startNode(s)
            local R, useBlock = punchReach() - 0.35, scaffoldId() ~= nil
            targets, nextReady = farmerScan(floor(s.x), floor(s.y - 0.475), 32,
                reachFilter(sy * w.w + sx, R, useBlock))
            if FC ~= cfg or not cfg.run() or not alive() or Refs.World ~= w then return "wait" end
            if Move.farmerGroupRoute(s, cfg, targets, nearby, useBlock) then return "move" end
            if FC ~= cfg or not cfg.run() or not alive() or Refs.World ~= w then return "wait" end
            s = playerState() or s
        end
    end
    if farmerWorkInReach(s) > 0 then return "work" end
    if FC.yieldHarvest and FC.yieldHarvest() then return "harvest" end
    if FC.batch and FC.plant and FC.seed and fcSeeds() <= 0 then
        local refill = Farmer.refillSeed(FC.seed)
        if refill == "picked" or refill == "ready" then return "work" end
        if refill == "waiting" then return "refill" end
        if refill == "cancelled" then return "wait" end
    end
    local R = FC.batch and math.max(FC.harvest and punchReach() or 0, FC.plant and buildReach() or 0) - 0.35
        or farmReach() - 0.35
    local useBlock = scaffoldId() ~= nil
    local sx, sy = startNode(s)
    local px, py = floor(s.x), floor(s.y - 0.475)
    if not targets then
        targets, nextReady = farmerScan(px, py, 8, reachFilter(sy * w.w + sx, R, useBlock))
    end
    if not FC.run() or not alive() then return "wait" end
    if #targets == 0 then return "idle", nextReady end
    if FC.batch then
        R = (targets[1].kind == "harvest" and punchReach() or buildReach()) - 0.35
    end
    -- Fokus panen memakai jangkauan asli ke segala arah, termasuk beda baris.
    -- Mode tanam tetap mendekati baris pohon untuk mengambil hasil panennya.
    targets.los = targets[1].kind == "harvest" and not FC.focusHarvest
    if targets[1].kind == "plant" then targets.cancel = FC.yieldHarvest end
    travelGroup(sx, sy, targets, R, useBlock, FC.skip, FarmerFail)
    return "move"
end

function Farmer.setHarvest(on)
    Farmer.Harvest, Farmer.HarvestOnly, Farmer.Drop = on == true, on == true, false
    if on then
        Farmer.Plant = false
        Farmer.RefillStatus = "Tidak aktif saat harvest saja"
        if UI.FarmerPlantToggle then pcall(function() UI.FarmerPlantToggle:Set(false) end) end
    end
    table.clear(Farmer.Skip)
    if Farmer.Running then FC = farmerCfg() end
    if Auto.updateFarmerStatus then Auto.updateFarmerStatus() end
end

function Farmer.setPlant(on)
    Farmer.Plant, Farmer.Drop = on == true, false
    if on then
        Farmer.HarvestOnly = false -- Auto Plant adalah pilihan tambahan yang disengaja
        Farmer.RefillStatus = "Otomatis ambil seed pilihan saat habis"
    elseif Farmer.Harvest then
        Farmer.HarvestOnly = true
        Farmer.RefillStatus = "Tidak aktif saat harvest saja"
    end
    table.clear(Farmer.Skip)
    if Farmer.Running then FC = farmerCfg() end
    if Auto.updateFarmerStatus then Auto.updateFarmerStatus() end
end

-- Item hasil panen yang sudah hampir penuh (kompatibilitas versi lama).
-- Farmer tidak menawarkan hasil untuk auto drop, termasuk jika Titik Drop sudah diatur.
function Farmer.dropList()
    return {}
end

local function farmerLoop()
    local lastUi = 0
    while Farmer.Running and alive() do
        task.wait()
        if os.clock() - lastUi > 0.5 then
            lastUi = os.clock()
            updateFarmerStatus()
        end
        FC = farmerCfg()
        if not Refs.World then
            Farmer.Status = "Menunggu karakter / world..."
            task.wait(0.5)
        else
            local r, nextReady = fieldStep()
            if r == "wait" and not playerState() then
                Farmer.Status = "Menunggu karakter / world..."
            end
            if r == "idle" then
                local parts = {}
                if Farmer.Harvest then
                    parts[#parts + 1] = nextReady and ("pohon siap ±" .. math.ceil(nextReady) .. " dtk") or "tidak ada pohon"
                end
                if FC.plant then
                    parts[#parts + 1] = (seedCount() <= 0)
                        and (Farmer.RefillStatus or "seed habis / belum dipilih") or "tidak ada tempat tanam"
                end
                Farmer.Status = "Menunggu: " .. table.concat(parts, ", ")
                if not waitAuto(250) then break end
            end
        end
    end
    releaseInput()
end

local function setFarmerVisual()
    if UI.FarmerToggle then pcall(function() UI.FarmerToggle:Set(Farmer.Running) end) end
end

stopFarmer = function(reason)
    Farmer.Running = false
    autoEnd()
    setFarmerVisual()
    Farmer.Status = reason or "Dihentikan"
    if reason then
        notify("Farmer", reason, 5)
        if not string.find(reason, "^Dihentikan") then Hook.send("stop", "Farmer berhenti: " .. reason) end
    end
    updateFarmerStatus()
end

local function startFarmer()
    if Farmer.Running then return end
    local err = checkAutoStart()
    if not err and not Farmer.Harvest and not Farmer.Plant then
        err = "Aktifkan Auto Harvest atau Auto Plant"
    end
    if not err and not Farmer.Harvest and not Farmer.SeedId then
        err = "Pilih seed dulu untuk Auto Plant"
    end
    if err then
        notify("Farmer", err, 4)
        setFarmerVisual()
        return
    end
    if Farmer.Harvest and not Refs.Trees and not findTreeRefs() then
        notify("Farmer", "Data pohon tidak ketemu: Auto Harvest tidak bisa cek pohon siap", 5)
    end
    if Splice.Running and Splice.stop then Splice.stop("Dihentikan karena Farmer dimulai") end
    if Pabrik.Running and Pabrik.stop then Pabrik.stop("Dihentikan karena Farmer dimulai") end
    if Build.Running and Build.stop then Build.stop("Dihentikan karena Farmer dimulai") end
    if State.Running then stopFarm("Dihentikan karena Farmer dimulai") end
    if Clear.Running then stopClear("Dihentikan karena Farmer dimulai") end
    table.clear(Farmer.Skip)
    table.clear(FarmerFail)
    table.clear(BadEdge)
    table.clear(Farmer.Row)
    Farmer.DropOffUntil = 0
    Farmer.SweepDir = nil
    Farmer.BatchHarvest, Farmer.BatchPlanted = 0, 0
    Farmer.RefillNext, Farmer.RefillSkip, Farmer.RefillWorld, Farmer.RefillFor = 0, {}, nil, nil
    Farmer.RefillStatus = "Otomatis ambil seed pilihan saat habis"
    Farmer.Status = "Mulai..."
    Farmer.Running = true
    autoBegin()
    setFarmerVisual()
    updateFarmerStatus()
    task.spawn(function()
        local ok, e = pcall(farmerLoop)
        if not ok then
            warn("[Xoercy.net] Farmer error: " .. tostring(e))
            if Farmer.Running then stopFarmer("Error: " .. tostring(e)) end
        end
    end)
end

---------------------------------------------------------------------
-- SPLICE KELILING: tanam Seed A + splice Seed B di seluruh world
---------------------------------------------------------------------
-- Cara kerja (sama seperti Farmer, tapi aksinya splice):
--   1. Kerjakan semua tile yang terjangkau dari posisi sekarang:
--        tile kosong (di bawahnya block) -> tanam A, lalu splice B ke pohon A itu
--        pohon A yang belum di-splice     -> splice B
--   2. Kalau tidak ada lagi yang terjangkau: cari tile terdekat, jalan ke sana pakai A*.
--   Pohon yang sudah siap panen tidak bisa di-splice (aturan game), jadi dilewati.
local SpliceFail = {}

local function spliceInv()
    return invCount(Splice.A or 0), invCount(Splice.B or 0)
end

-- Jenis kerja di tile ini: "plant" | "splice" | nil
local function spliceKind(x, y, st)
    local A = Splice.A
    local id = fgIdAt(x, y)
    if id == 0 then
        local a, b = spliceInv()
        if a > 0 and b > 0 and plantSpotOk(x, y, A) then return "plant" end
        return nil
    end
    if id ~= A then return nil end
    local t = Auto.treeEntry(x, y)
    if type(t) == "table" and t.s == true then return nil end -- sudah di-splice
    local ra = treeReadyAt(x, y, id)
    if ra and st >= ra then return nil end -- sudah siap panen
    local _, b = spliceInv()
    if b > 0 and canWorkAt(x, y) then return "splice" end
    return nil
end

local function spliceOnce(x, y)
    local w = Refs.World
    local f = w and rawget(w, "spliceSeed")
    if type(f) ~= "function" then return false, "fungsi splice game tidak ketemu" end
    local ok, made = pcall(f, x, y, Splice.B)
    if ok and made and ItemDB[made] then
        pcall(function() Refs.Inv:remove(Splice.B, 1) end)
        if Refs.SetTile then pcall(Refs.SetTile, "fg", x, y, made, true) end -- ganti di layar saja
        Splice.Made += 1
        Splice.Status = ("Splice jadi %s (%d,%d)"):format(itemName(made), x, y)
        return true
    end
    return false, "ditolak server"
end

-- Kerjakan 1 tile: tanam A (kalau kosong) lalu splice B
local function spliceTile(t)
    local A = Splice.A
    if fgIdAt(t.x, t.y) == 0 then
        if invCount(A) <= 0 then return false end
        sendSetTile("fg", t.x, t.y, A)
        pcall(function() Refs.Inv:remove(A, 1) end)
        Splice.Planted += 1
        Splice.Status = ("Tanam %s (%d,%d)"):format(itemName(A), t.x, t.y)
        if not waitAuto(Splice.Ms) then return false end
    end
    if fgIdAt(t.x, t.y) ~= A then
        skipTile(Splice.Skip, t.idx, 30)
        return true
    end
    local ok, why = spliceOnce(t.x, t.y)
    if not ok then
        SpliceFail[t.idx] = (SpliceFail[t.idx] or 0) + 1
        skipTile(Splice.Skip, t.idx, 60)
        Splice.Status = ("Gagal splice (%d,%d): %s"):format(t.x, t.y, tostring(why))
    end
    waitAuto(Splice.Ms)
    return true
end

local function spliceWorkInReach(s)
    local w = Refs.World
    local W = w.w
    local R = farmReach() - 0.08
    local cx, cy = s.x, s.y - 0.475
    local now = os.clock()
    local st = workspace:GetServerTimeNow()
    local list = {}
    for ty = math.max(0, floor(cy - R - 0.5)), math.min(floor(cy + R + 0.5), w.h - 1) do
        for tx = math.max(0, floor(cx - R - 0.5)), math.min(floor(cx + R + 0.5), W - 1) do
            if stateReaches(s, tx, ty, R) then
                local idx = ty * W + tx
                if Splice.Row.y == ty and not skipped(Splice.Skip, idx, now) and spliceKind(tx, ty, st) then
                    list[#list + 1] = { x = tx, y = ty, idx = idx }
                end
            end
        end
    end
    table.sort(list, function(a, b)
        if a.x ~= b.x then return a.x < b.x end
        return a.y < b.y
    end)
    local done = 0
    for _, t in ipairs(list) do
        if not Splice.Roaming or not alive() then return done end
        local cur = playerState()
        if not cur or not stateReaches(cur, t.x, t.y, R) then return done end
        if not spliceTile(t) then return done end
        done += 1
    end
    return done
end

-- Tile kerja berikutnya: rapi per baris (baris yang sedang dikerjakan / terdekat),
-- dari kiri ke kanan
local function spliceScan(px, py, maxN, filter)
    local w = Refs.World
    local W, H = w.w, w.h
    local now = os.clock()
    local st = workspace:GetServerTimeNow()
    local rows = {} -- [y] = tile kerja paling kiri di baris itu
    local scanned = 0
    for y = 0, H - 1 do
        for x = 0, W - 1 do
            local idx = y * W + x
            if not rows[y] and not skipped(Splice.Skip, idx, now) and spliceKind(x, y, st) then
                if filter and not filter[idx] then
                    skipTile(Splice.Skip, idx, 60)
                else
                    rows[y] = { x = x, y = y, idx = idx }
                end
            end
        end
        scanned += W
        if scanned > 6000 then
            scanned = 0
            task.wait()
            if not Splice.Roaming then return {} end
        end
    end
    local lock, pick, pk = Splice.Row.y, nil, nil
    for y, t in pairs(rows) do
        local k = (y == lock) and -1 or math.abs(y - py)
        if not pick or k < pk or (k == pk and y < pick.y) then pick, pk = t, k end
    end
    Splice.Row.y = pick and pick.y or nil
    return pick and { pick } or {}
end

local function spliceRoamLoop(runId)
    while Splice.Roaming and Splice.Running and alive() and Splice.RunId == runId do
        task.wait()
        local w = Refs.World
        local s = playerState()
        if not w or not s or s.dead then
            releaseInput()
            Splice.Status = "Menunggu karakter / world..."
            task.wait(0.5)
            continue
        end
        if not s.grounded then
            releaseInput()
            continue
        end
        releaseInput()
        local a, b = spliceInv()
        if b <= 0 then
            if Splice.stop then Splice.stop("Seed habis") end
            break
        end
        -- 1) kerjakan yang terjangkau
        if spliceWorkInReach(s) > 0 then continue end
        -- 2) jalan ke tile terdekat
        local R = farmReach() - 0.35
        local sx, sy = startNode(s)
        local px, py = floor(s.x), floor(s.y - 0.475)
        local targets = spliceScan(px, py, 8, reachFilter(sy * w.w + sx, R, false))
        if not Splice.Roaming or not alive() then break end
        if #targets == 0 then
            Splice.Status = (a <= 0) and "Seed A habis, tidak ada pohon A yang bisa di-splice"
                or "Menunggu: tidak ada tempat tanam / pohon untuk di-splice"
            if not waitAuto(1000) then break end
            continue
        end
        travelGroup(sx, sy, targets, R, false, Splice.Skip, SpliceFail)
    end
    releaseInput()
end

local function startSpliceRoam()
    if not OrigIsDown then AutoInput.bindMenu() end
    if not OrigIsDown then return AutoInput.Error or "Kontrol gerak game belum terhubung" end
    table.clear(Splice.Row)
    if not playerState() then return "Kamu belum masuk world" end
    if not Refs.Trees then findTreeRefs() end
    table.clear(Splice.Skip)
    table.clear(SpliceFail)
    table.clear(BadEdge)
    Splice.Roaming = true
    autoBegin()
    local id = Splice.RunId
    task.spawn(function()
        local ok, e = pcall(spliceRoamLoop, id)
        if not ok then
            warn("[Xoercy.net] Splice error: " .. tostring(e))
            if Splice.Running and Splice.stop then Splice.stop("Error: " .. tostring(e)) end
        end
    end)
    return nil
end

local function stopSpliceRoam()
    Splice.Roaming = false
    autoEnd()
    releaseInput()
end

-- Jalan ke 1 tile tertentu (dipakai Penjaga: balik ke posisi Auto Farm).
-- Pakai A* yang sama, tanpa taruh block.
local function walkTo(tx, ty, maxSec, cancel)
    local w = Refs.World
    if not w or not OrigIsDown then return false end
    if tx < 0 or ty < 0 or tx >= w.w or ty >= w.h then return false end
    Move.Homing = true
    autoBegin()
    local goal = { [ty * w.w + tx] = true }
    local t0, ok = os.clock(), false
    while alive() and Move.Homing and os.clock() - t0 < (maxSec or 30) do
        if cancel and cancel() then break end
        local s = playerState()
        if not s or s.dead then
            task.wait(0.3) -- tunggu respawn / world selesai dimuat
        else
            local sx, sy = startNode(s)
            if sx == tx and sy == ty and s.grounded then
                ok = true
                break
            end
            local path = astar(sx, sy, goal, tx, ty, 0.5, false)
            if not path then break end -- tidak ada jalan
            if #path > 0 then
                local _, why = followPath(path, cancel)
                if why == "cancelled" then break end
            end
            releaseInput()
            task.wait(0.15)
        end
    end
    Move.Homing = false
    autoEnd()
    return ok
end

---------------------------------------------------------------------
-- LAHAN: bentuk farm world
---------------------------------------------------------------------
-- Baris block dari Y atas ke bawah, selalu 1 tile kosong di antaranya (tempat pohon & jalan).
-- Jumlah baris otomatis: turun terus menembus tanah sampai bedrock. Kalau bedrock jatuh di baris
-- lahan, bedrock itu jadi lantai baris terakhir (tanah tepat di atas bedrock ikut digali).
-- (tanah di celah baris digali Bangun Lahan, tanah di baris lahan dipakai sebagai lahan).
-- Kedua ujung baris dibuat tangga (lihat landCols).
-- Hasil disimpan sebentar (dipanggil sangat sering oleh Pabrik / status).
local function landRows()
    local w = Refs.World
    if not w then return {} end
    if Land.Picture then
        -- selebar world, mulai dari paling atas; baris sejajar dengan pijakan pintu
        local door = w.spawn and tonumber(w.spawn.Y)
        Land.X0, Land.X1 = 0, w.w - 1
        Land.Y0 = (door and (door + 1) % 2 == 1) and 1 or 2
    end
    local x0 = math.clamp(math.floor(math.min(Land.X0, Land.X1)), 0, w.w - 1)
    local x1 = math.clamp(math.floor(math.max(Land.X0, Land.X1)), 0, w.w - 1)
    local y0 = math.max(1, math.floor(Land.Y0))
    local c = Land.Cache
    local now = os.clock()
    if c and c.w == w and c.x0 == x0 and c.x1 == x1 and c.y0 == y0 and now - c.at < 2 then
        return c.rows
    end
    local rows = {}
    local span = x1 - x0 + 1
    -- block yang tidak bisa dipecah (bedrock dll)
    local function hard(x, y)
        local id = fgIdAt(x, y)
        if id == 0 then return false end
        local it = ItemDB[id]
        return it ~= nil and it.solid == true and not canBreak(id)
    end
    local y = y0
    while y <= w.h - 2 and #rows < 40 do
        local hg, hr = 0, 0
        for x = x0, x1 do
            if hard(x, y - 1) then hg += 1 end
            if hard(x, y) then hr += 1 end
        end
        if hg * 2 > span then break end -- celahnya bedrock: berhenti
        rows[#rows + 1] = y
        if hr * 2 > span then break end -- baris ini bedrock: jadi lantai paling bawah
        y += 2
    end
    Land.Cache = { w = w, x0 = x0, x1 = x1, y0 = y0, at = now, rows = rows }
    return rows
end

-- Tile lahan sudah jadi? (block padat apa saja, bukan pohon / lava / duri)
function Build.done(x, y)
    local id = fgIdAt(x, y)
    if id == 0 then return false end
    local it = ItemDB[id]
    if not it or it.kind == "seed" or not it.solid then return false end
    return not (it.deadly or it.hurts or it.laser)
end

-- Kolom block baris ke-k (0 = paling atas). Tangga 2 kolom di KIRI dan KANAN:
--   baris ke-1, 3, 5.. : x0+1 .. x1-1              (kolom x0 & x1 kosong)
--   baris ke-2, 4, 6.. : x0, x0+2 .. x1-2, x1      (kolom x0+1 & x1-1 kosong)
-- Jadi dari ujung mana saja bisa turun (jatuh 2 tile ke anak tangga di bawahnya)
-- dan naik (lompat 2 tile), selang-seling seperti tangga.
local function landCols(k)
    local w = Refs.World
    local x0 = math.clamp(math.floor(math.min(Land.X0, Land.X1)), 0, w.w - 1)
    local x1 = math.clamp(math.floor(math.max(Land.X0, Land.X1)), 0, w.w - 1)
    local cols = {}
    if Land.Picture then
        local m = math.clamp(math.floor(Land.Margin), 1, 4)
        if x1 - x0 < m * 2 + 1 then m = 0 end
        for x = x0 + m, x1 - m do cols[#cols + 1] = x end
        return cols
    end
    if x1 - x0 < 4 then -- terlalu sempit untuk tangga
        for x = x0, x1 do cols[#cols + 1] = x end
    elseif k % 2 == 0 then
        for x = x0 + 1, x1 - 1 do cols[#cols + 1] = x end
    else
        cols[#cols + 1] = x0
        for x = x0 + 2, x1 - 2 do cols[#cols + 1] = x end
        cols[#cols + 1] = x1
    end
    return cols
end

local function inLandRect(x, y)
    local rows = landRows()
    if #rows == 0 then return false end
    local x0 = math.min(Land.X0, Land.X1)
    local x1 = math.max(Land.X0, Land.X1)
    return x >= x0 and x <= x1 and y >= rows[1] - 1 and y <= rows[#rows]
end

-- Tile block lahan: [idx] = true
local function landBlockSet()
    local set = {}
    local w = Refs.World
    if not w then return set end
    for k, y in ipairs(landRows()) do
        for _, x in ipairs(landCols(k - 1)) do set[y * w.w + x] = true end
    end
    return set
end

-- Tile tanam lahan (di atas block yang sudah terpasang): [idx] = true
local function landPlantSet()
    local set = {}
    local w = Refs.World
    if not w then return set end
    for k, y in ipairs(landRows()) do
        for _, x in ipairs(landCols(k - 1)) do
            if fgIdAt(x, y) ~= 0 and y - 1 >= 0 then set[(y - 1) * w.w + x] = true end
        end
    end
    return set
end

-- Hitung kebutuhan block lahan (+ sisa tile yang harus digali)
local function landInfo(blockId, P0, carve0)
    local info = { rows = 0, total = 0, need = 0, done = 0, blocked = 0, carve = 0 }
    local w = Refs.World
    if not w then return info end
    local rows = landRows()
    info.rows = #rows
    for k, y in ipairs(rows) do
        for _, x in ipairs(landCols(k - 1)) do
            info.total += 1
            if Build.done(x, y) then
                info.done += 1
            else
                info.need += 1
                if fgIdAt(x, y) ~= 0 then info.blocked += 1 end -- pohon / lava dll: dipecah dulu lalu dipasang
            end
        end
    end
    if carve0 then
        info.carve = #carve0
    else
        local P = P0 or (Build.plan and Build.plan())
        if P then info.carve = #Build.carveList(P) end
    end
    return info
end

-- Seed <-> block (seed biasanya id block + 1, kecuali item khusus yang punya seedId)
local function seedOfBlock(block)
    local it = block and ItemDB[block]
    if not it then return nil end
    local sid = it.seedId or (block + 1)
    local sd = ItemDB[sid]
    if sd and sd.kind == "seed" then return sid end
    return nil
end

local function blockOfSeed(seed)
    if not seed then return nil end
    local b = seed - 1
    local it = ItemDB[b]
    if it and it.kind ~= "seed" and (it.seedId == nil or it.seedId == seed) then return b end
    return nil
end

-- Hitungan menunggu dan tile acuan memakai waktu matang paling awal yang
-- masih ada. Menanam tile baru tidak mereset waktu tile sebelumnya.
local function readyTreeCount(whole, only, skip)
    local w = Refs.World
    if not w then return 0 end
    local st = workspace:GetServerTimeNow()
    local x0, x1, y0, y1 = 0, w.w - 1, 0, w.h - 1
    if not whole then
        local rows = landRows()
        if #rows == 0 then return 0 end
        x0 = math.max(0, math.min(Land.X0, Land.X1))
        x1 = math.min(w.w - 1, math.max(Land.X0, Land.X1))
        y0, y1 = math.max(0, rows[1] - 1), rows[#rows]
    end
    local n, nxt, first, missing = 0, nil, nil, 0
    for y = y0, y1 do
        for x = x0, x1 do
            local id = fgIdAt(x, y)
            if id ~= 0 and (not only or id == only) then
                local ra = treeReadyAt(x, y, id)
                if ra then
                    local idx = y * w.w + x
                    if not first or ra < first.at or (ra == first.at and idx < first.idx) then
                        first = { x = x, y = y, id = id, idx = idx, at = ra }
                    end
                    if st >= ra then
                        if not skip or not skipped(skip, y * w.w + x) then n += 1 end
                    elseif not nxt or ra - st < nxt then
                        nxt = ra - st
                    end
                elseif ItemDB[id] and ItemDB[id].kind == "seed" then
                    missing += 1
                end
            end
        end
    end
    return n, nxt, first, missing
end

---------------------------------------------------------------------
-- PABRIK
---------------------------------------------------------------------
-- Fase (berputar terus):
--   PANEN : panen semua pohon siap di lahan (berhenti kalau block / seed hampir 200)
--   AMBIL : pungut block yang sesuai seed pilihan dari hasil panen di world ini
--   BREAK : jalan ke posisi break, Auto Farm di tile pabrik; jeda saat pohon siap.
--   TANAM : setelah break, tanam seed di semua tile lahan yang kosong
--   Pohon siap didahulukan selama inventori masih punya ruang hasil panen.
--   TUNGGU: tunggu pohon siap, lalu kembali ke PANEN
--   Kapan saja seed >= batas drop -> pergi drop (seed - sisakan), lalu pulang.
-- Inventori maksimal 200 per item, jadi semua fase dijaga supaya tidak penuh.
-- Drop yang jatuh di tempat drop tidak di-collect lagi.
local BOOT_SEEDS = 10 -- (mode produksi) cukup seed segini untuk mulai tanam
local CAP = 190       -- batas aman jumlah item (maksimal 200 per item)

local function pabrikCfg(o, harvest, plant)
    local plantSet, area = nil, nil
    if not o.whole then
        plantSet = landPlantSet()
        area = inLandRect
    end
    return {
        run = o.live,
        harvest = harvest,
        plant = plant and invCount(o.seed) > 0,
        seed = o.seed,
        skip = Pabrik.Skip,
        hms = Farmer.HarvestMs,
        pms = Farmer.PlantMs,
        area = area,
        plantSet = plantSet,
        exclude = o.exclude,
        row = Pabrik.Row,
        collect = not harvest, -- panen dahulu; perjalanan ambil block punya fase sendiri
        status = function(t) Pabrik.Status = t end,
        onHarvest = function() Pabrik.Harvested += 1 end,
        onPlant = function() Pabrik.Planted += 1 end,
        yieldHarvest = (not harvest and plant) and function() return Pabrik.wantHarvest(o) end or nil,
    }
end

-- Baca pohon aktual setiap 250 ms. Countdown hanya untuk status, bukan
-- alasan menahan panen sampai satu sesi break / tanam habis.
function Pabrik.wantHarvest(o)
    if not o.live() or not alive() or Pabrik.Traveling then return false end
    if invCount(o.seed) >= CAP - 20 or invCount(o.block) >= CAP - 20 then return false end
    local now, w = os.clock(), Refs.World
    if not w then return false end
    if now < (o.harvestRetryAt or 0) then return false end
    if o.readyWorld ~= w or o.readyWhole ~= o.whole or now >= (o.readyCheckAt or 0) then
        o.readyCount = readyTreeCount(o.whole, nil, Pabrik.Skip)
        o.readyWorld, o.readyWhole, o.readyCheckAt = w, o.whole, now + 0.25
    end
    return (o.readyCount or 0) > 0
end

-- Satu pengambilan block per langkah. Jumlah yang benar-benar masuk tas
-- menjadi acuan, bukan hilangnya drop atau keberhasilan berjalan saja.
function Pabrik.takeBlocks(o)
    local w = Refs.World
    local function live() return o.live() and alive() and Refs.World == w and not Pabrik.Traveling end
    if not w or not live() then return "cancelled" end
    if Pabrik.wantHarvest(o) then return "harvest" end
    if o.takeWorld ~= w or o.takeBlock ~= o.block then
        o.takeWorld, o.takeBlock, o.takeSkip = w, o.block, {}
        o.takePending, o.takeUnreadable = false, false
    end
    o.takePending, o.takeUnreadable = false, false
    if invCount(o.block) >= CAP then return "full" end
    if Refs.Inv then
        local okr, room = pcall(function() return Refs.Inv:room(o.block) end)
        if okr and type(room) == "number" and room <= 0 then return "full" end
    end
    if not Drops.list then pcall(findDropRefs) end -- tanpa pemindaian getgc
    if not Drops.list then
        o.takeUnreadable = true
        o.takeStatus = "Daftar drop block belum terbaca; tekan Hubungkan ke game"
        Pabrik.Status = o.takeStatus
        return "none"
    end
    local s, now = playerState(), os.clock()
    if not s or s.dead then return "cancelled" end
    local best, distance
    local zone = Pabrik.Zone
    if zone and zone.world ~= rawget(w, "name") then zone = nil end
    for _, d in ipairs(Drops.snapshot()) do
        if d.id == o.block and d.n > 0 and not d.display
            and d.x >= 0 and d.y >= 0 and d.x < w.w and d.y < w.h
            and not solidAt(floor(d.x), floor(d.y))
            and (o.whole or inLandRect(floor(d.x), floor(d.y)))
            and not (zone and abs(d.x - zone.x) <= 2.5 and abs(d.y - zone.y) <= 2.5) then
            o.takePending = true
            if canTry(d, now) and (not o.takeSkip[d.uid] or now >= o.takeSkip[d.uid]) then
                local dx, dy = d.x - s.x, d.y - (s.y - 0.475)
                local dd = dx * dx + 4 * dy * dy
                if not distance or dd < distance then best, distance = d, dd end
            end
        end
    end
    if not best then
        o.takeStatus = o.takePending and "Block belum masuk tas; coba pengambilan lagi sebentar" or nil
        return "none"
    end
    local before = invCount(o.block)
    local function cancel()
        return not live() or invCount(o.block) > before or Pabrik.wantHarvest(o)
    end
    local function takeNearby()
        if cancel() or State.CollectMode ~= "Remote" or Drops.key(Drops.list, best) == nil
            or not canTry(best, os.clock()) then return end
        local cur, R = playerState(), (State.CollectRadius or 3) + 0.2
        if cur and abs(best.x - cur.x) <= R and abs(best.y - (cur.y - 0.475)) <= R then
            pcall(takeDrop, best)
        end
    end
    o.takeStatus = ("Ambil block %s di (%d,%d)"):format(itemName(o.block), floor(best.x), floor(best.y))
    Pabrik.Status = o.takeStatus
    takeNearby()
    if live() and invCount(o.block) <= before and not Pabrik.wantHarvest(o) then
        pcall(Move.visitDrop, best, cancel)
    end
    releaseInput()
    if not live() then return "cancelled" end
    if Pabrik.wantHarvest(o) then return "harvest" end
    takeNearby()
    local untilAt = os.clock() + 0.6
    while live() and not Pabrik.wantHarvest(o) and invCount(o.block) <= before
        and best.taking and os.clock() < untilAt do
        task.wait(0.05)
    end
    if not live() then return "cancelled" end
    if Pabrik.wantHarvest(o) then return "harvest" end
    local got = invCount(o.block) - before
    if got > 0 then
        Pabrik.BlocksTaken = (Pabrik.BlocksTaken or 0) + got
        o.takeStatus = ("Block masuk tas +%d; siapkan sesi break"):format(got)
        Pabrik.Status = o.takeStatus
        return "picked", got
    end
    o.takeSkip[best.uid] = os.clock() + 3
    o.takeStatus = "Block belum masuk tas; coba drop lain sebelum lanjut break"
    Pabrik.Status = o.takeStatus
    return "waiting"
end

-- Break block di posisi pabrik (pakai Auto Farm dengan tile & block pabrik)
local function pabrikBreak(o)
    if Pabrik.wantHarvest(o) then return true, "harvest" end
    if os.clock() < (Pabrik.BreakFailUntil or 0) then return false end
    local s = playerState()
    if not s then return false end
    local hx, hy = startNode(s)
    if hx ~= Pabrik.BreakX or hy ~= Pabrik.BreakY then
        Pabrik.Status = ("Jalan ke posisi break (%d,%d)"):format(Pabrik.BreakX, Pabrik.BreakY)
        if not walkTo(Pabrik.BreakX, Pabrik.BreakY, 45, function()
            return not o.live() or Pabrik.wantHarvest(o)
        end) then
            if Pabrik.wantHarvest(o) then return true, "harvest" end
            if not o.live() then return false end
            Pabrik.Status = "Gagal jalan ke posisi break, dicoba lagi nanti"
            Pabrik.BreakFailUntil = os.clock() + 30
            return false
        end
    end
    if not o.live() then return false end
    if Pabrik.wantHarvest(o) then return true, "harvest" end
    State.Override = { offsets = Pabrik.Tiles, block = o.block, mode = "Place + Break" }
    State.Quiet = true
    State.WaitingDrops, State.WorkReason = nil, nil
    table.clear(HitCount)
    table.clear(PlacedAt)
    State.Running = true
    State.RunId = (State.RunId or 0) + 1
    local id = State.RunId
    local acts0 = State.Placed + State.Broken
    local lastActs, lastActAt = acts0, os.clock()
    local harvestInterrupt = false
    task.spawn(function() -- pengawas sesi break
        while State.Running and State.RunId == id do
            task.wait(0.25)
            if not State.Running or State.RunId ~= id then break end
            local sd = invCount(o.seed)
            local acts = State.Placed + State.Broken
            if acts ~= lastActs then lastActs, lastActAt = acts, os.clock() end
            if Pabrik.wantHarvest(o) then
                harvestInterrupt = true
                Pabrik.Status = "Pohon siap, jeda break lalu panen"
                State.Running = false
                break
            end
            if not o.live() or sd >= CAP
                or (o.drop and Pabrik.Drop and sd >= Pabrik.DropAt)
                or (o.breakMode ~= "always" and sd >= BOOT_SEEDS)
                or (not Drops.WorkBusy and os.clock() - lastActAt > 8) then -- 8 detik tidak ada place / pukul: jangan diam di sini
                State.Running = false
            end
        end
    end)
    Pabrik.CollectReason = nil
    Pabrik.Status = "Break " .. itemName(o.block) .. " di posisi pabrik"
    local ok, e = pcall(farmLoop, id)
    if not ok then warn("[Xoercy.net] Pabrik break error: " .. tostring(e)) end
    State.Running = false
    State.Override = nil
    State.Quiet = false
    if not harvestInterrupt and State.Placed + State.Broken == acts0 and invCount(o.block) > 0 then
        Pabrik.CollectReason = State.WaitingDrops and State.WorkReason or nil
        Pabrik.BreakFailUntil = os.clock() + (Pabrik.CollectReason and 2 or 60)
        Pabrik.Status = Pabrik.CollectReason or "Sesi break tanpa aksi: cek posisi & tile break (dicoba lagi 1 menit)"
    end
    return true, harvestInterrupt and "harvest" or nil
end

-- "WORLD" / "WORLD:ID" / ":ID" -> nama world, id pintu
local function parseDropText(raw0)
    local raw = tostring(raw0 or ""):gsub("%s", "")
    local name, door = string.match(raw, "^([^:]*):(.+)$")
    if not name then name = raw end
    name = string.upper(name):gsub("[^A-Z0-9]", "")
    if door == "" then door = nil end
    return name, door
end

local function parseDropTarget()
    return parseDropText(Pabrik.DropWorld)
end

-- Pindah world (lewat menu game), bisa langsung ke pintu tertentu
local function goWorld(name, door)
    if Guard.worldName() ~= "" then
        Guard.leaveWorld()
        task.wait(2)
    end
    if door and Refs.World then rawset(Refs.World, "arriveDoor", door) end
    local ok, err = Guard.enterWorld(name)
    if ok then
        task.wait(1.5)
        Guard.afterEnter()
    end
    return ok, err
end

-- Drop pakai fungsi drop game (item jatuh di depan karakter)
local function dropItems(id, n, live)
    local world, inventory = Refs.World, Refs.Inv
    local hud = Refs.Hud
    local f = hud and rawget(hud, "onDrop")
    if type(f) ~= "function" then return 0, "fungsi drop game tidak ketemu" end
    local wanted, gotTotal, flipped = math.max(0, math.floor(n)), 0, false
    local function valid() return live() and alive() and Refs.World == world and Refs.Inv == inventory end
    while gotTotal < wanted and valid() do
        local before = invCount(id)
        if before <= 0 then return gotTotal, "Item tersisa di tas tidak mencukupi untuk drop" end
        local amount = math.min(wanted - gotTotal, before, 200)
        local ok, accepted, detail = pcall(f, id, amount)
        if not ok then return gotTotal, "Drop gagal: " .. tostring(accepted):sub(1, 160) end
        if not valid() then return gotTotal, "Drop dibatalkan karena world / sesi berubah" end
        local message = type(detail) == "string" and detail or (type(accepted) == "string" and accepted or "")
        local lower = string.lower(message)
        if accepted == false and (lower:find("full", 1, true) or lower:find("penuh", 1, true)
            or lower:find("too many", 1, true)) then
            return gotTotal, "Drop ditolak game: " .. message
        end
        local ping = 0.1
        pcall(function() ping = LocalPlayer:GetNetworkPing() end)
        local deadline, stableAt, candidate = os.clock() + math.clamp(1 + 3 * ping, 1.5, 3), nil, 0
        repeat
            task.wait(0.05)
            if not valid() then return gotTotal, "Drop dibatalkan karena world / sesi berubah" end
            local delta = math.max(0, before - invCount(id))
            if delta > 0 and delta <= amount then
                if delta ~= candidate then candidate, stableAt = delta, os.clock() end
                if stableAt and os.clock() - stableAt >= 0.4 then break end
            else candidate, stableAt = 0, nil end
        until os.clock() >= deadline and (not stableAt or os.clock() - stableAt >= 0.4)
        if candidate > 0 and stableAt and os.clock() - stableAt >= 0.4 then
            gotTotal = gotTotal + candidate
            if gotTotal < wanted then task.wait(0.35) end
        elseif accepted == false and not flipped then
            -- Retry a facing change only after an explicit rejection. A void
            -- response might still be in flight, so it must never be duplicated.
            flipped = true
            local st, was = playerState(), AutoInput.active
            local right = st and (st.facing or 1) < 0
            AutoInput.active, AutoInput.right, AutoInput.left = true, right, not right
            task.wait(0.06)
            releaseInput()
            AutoInput.active = was and valid()
            task.wait(0.3)
        else
            return gotTotal, "Drop belum dikonfirmasi; world/tile mungkin penuh atau tidak ada izin. Item tersisa tetap di tas"
        end
    end
    if not valid() then return gotTotal, "Drop dibatalkan" end
    return gotTotal, nil
end


-- Titik drop bersama (dipakai Pabrik dan Auto Farm):
-- pergi ke titik drop (bisa world lain / WORLD:ID), drop item, lalu pulang ke world asal.
-- items = { { id =, n = }, ... }  -> it.got diisi jumlah yang berhasil di-drop
-- Hasil: ok, alasan ("nopoint" | "home" | teks error)
local function dropTrip(items, live, say, target)
    say = say or function() end
    local name, door, dx, dy
    if target then
        name, door = parseDropText(target.world)
        dx, dy = target.x, target.y
    else
        name, door = parseDropTarget()
        dx, dy = Pabrik.DropX, Pabrik.DropY
    end
    local home = Guard.worldName()
    if name == "" then name = home end
    if dx < 0 and not door and name == home then
        say("Titik drop belum diatur (tab Titik Drop), drop dilewati")
        return false, "nopoint"
    end
    Pabrik.Traveling = true
    local pendingUntil = os.clock() + 2
    while live() and Drops.Pool and Drops.Pool.busy > 0 and os.clock() < pendingUntil do task.wait(0.05) end
    if not live() or (Drops.Pool and Drops.Pool.busy > 0) then
        Pabrik.Traveling = false
        autoEnd()
        return false, "Collect belum selesai / sesi dihentikan; drop ditunda"
    end
    local away = name ~= home
    local ok, why = true, nil
    if away or door then
        say("Pergi ke " .. name .. (door and (":" .. door) or "") .. " untuk drop")
        local okw, err = goWorld(name, door)
        if not okw then ok, why = false, "gagal masuk " .. name .. " (" .. tostring(err) .. ")" end
    end
    if ok and live() and dx >= 0 then
        say(("Jalan ke posisi drop (%d,%d)"):format(dx, dy))
        if not walkTo(dx, dy, 60) then ok, why = false, "tidak bisa jalan ke posisi drop" end
    end
    if ok and live() then
        local s = playerState()
        if s then Pabrik.Zone = { world = Guard.worldName(), x = s.x, y = s.y - 0.475 } end
        for _, it in ipairs(items) do
            if not live() then break end
            local got, err = dropItems(it.id, it.n, live)
            it.got = got
            if got > 0 then
                local msg = ("Drop %s x%d di %s"):format(itemName(it.id), got, Guard.worldName())
                say(msg)
                notify("Drop", msg, 4)
                Hook.send("pabrik", msg)
            end
            if err then
                ok, why = false, err
                break
            end
        end
    end
    if not live() then ok, why = false, "Drop dibatalkan" end
    if not ok then
        say("Drop gagal: " .. tostring(why))
        notify("Drop", "Drop gagal: " .. tostring(why), 5)
        Hook.send("pabrik", "Drop gagal: " .. tostring(why))
    end
    -- pulang ke world asal
    if away and home ~= "" and live() then
        say("Pulang ke " .. home)
        local okh = goWorld(home, nil)
        if not okh and live() then
            task.wait(5)
            okh = goWorld(home, nil)
        end
        if not okh then
            Pabrik.Traveling = false
            autoEnd()
            return false, "home"
        end
    end
    Pabrik.Traveling = false
    autoEnd()
    return ok, why
end
Auto.dropTrip = dropTrip

-- Titik drop sudah diatur? (posisi, WORLD:ID, atau world lain)
function Pabrik.pointSet()
    if Pabrik.DropX >= 0 then return true end
    local name, door = parseDropTarget()
    if door then return true end
    return name ~= "" and name ~= Guard.worldName()
end

local function pabrikDrop(seed, n, live)
    local items = { { id = seed, n = n } }
    local ok, why = dropTrip(items, live, function(t) Pabrik.Status = t end)
    Pabrik.Dropped += items[1].got or 0
    if why == "home" then
        if Pabrik.stop then Pabrik.stop("Gagal pulang ke world pabrik " .. tostring(Pabrik.Home)) end
    elseif not ok then
        Pabrik.DropError = tostring(why)
        Pabrik.DropOffUntil = os.clock() + ((why == "nopoint") and 60 or 120)
    else
        Pabrik.DropError, Pabrik.DropOffUntil = nil, 0
    end
end

-- Auto Farm: seed / block hasil break sudah banyak -> jeda, drop, balik ke farm
local function farmDropOne(id, n, target)
    local s = playerState()
    if not s or n <= 0 then return end
    local hx, hy = startNode(s)
    local runId = State.RunId
    local function live() return State.Running and alive() and State.RunId == runId end
    State.DropPause = true
    task.wait(0.8) -- tunggu pukulan terakhir selesai
    local items = { { id = id, n = n } }
    local ok, why = dropTrip(items, live, function(t) State.LastAction = t end, target)
    State.Dropped += items[1].got or 0
    if not ok then
        State.DropError = tostring(why)
        State.DropOffUntil = os.clock() + ((why == "nopoint") and 60 or 120)
    else
        State.DropError, State.DropOffUntil = nil, 0
    end
    if why == "home" then
        stopFarm("Gagal pulang ke world farm")
    elseif live() then
        State.LastAction = ("Jalan balik ke posisi farm (%d,%d)"):format(hx, hy)
        if not walkTo(hx, hy, 60) then
            stopFarm("Gagal balik ke posisi farm, Auto Farm dihentikan")
        else
            State.LastAction = State.DropError and ("Drop tertunda: " .. State.DropError) or "Lanjut Auto Farm"
        end
    end
    State.DropPause = false
end

task.spawn(function()
    while alive() do
        task.wait(2)
        local sel = State.SelectedId
        local seed = sel and seedOfBlock(sel)
        local seedOn = seed and State.SeedDropAt > 0
        local blockOn = State.BlockDrop and sel and State.BlockDropAt > 0
        if State.Running and not State.Override and not State.DropPause and not Drops.WorkBusy
            and (not Drops.Pool or Drops.Pool.busy == 0)
            and os.clock() >= (State.DropOffUntil or 0) and (seedOn or blockOn) then
            if playerState() then
                -- seed: titik drop utama
                if seedOn and Pabrik.pointSet() then
                    local n = invCount(seed)
                    if n >= State.SeedDropAt and n > State.SeedKeep then
                        farmDropOne(seed, n - State.SeedKeep, nil)
                    end
                end
                -- block: koordinat khusus block kalau ada, kalau tidak titik utama
                if State.Running and blockOn and (State.BlockPoint[sel] or Pabrik.pointSet()) then
                    local n = invCount(sel)
                    if n >= State.BlockDropAt and n > State.BlockKeep then
                        farmDropOne(sel, n - State.BlockKeep, State.BlockPoint[sel])
                    end
                end
            end
        end
    end
end)

local PHASE_NAME = { panen = "PANEN", ambil = "AMBIL BLOCK", tanam = "TANAM", ["break"] = "BREAK", tunggu = "TUNGGU" }

local function breakReady()
    return Pabrik.BreakX >= 0 and next(Pabrik.Tiles) ~= nil and os.clock() >= (Pabrik.BreakFailUntil or 0)
end

-- 1 langkah pabrik. o = { seed, block, drop, breakMode, whole, exclude, live, phase }
-- Hasil: "drop" | "work" | "take" | "move" | "wait" | "break" | "next" | "idle" (+ detik ke pohon siap)
local function pabrikStep(o)
    if not o.live() or not alive() then return "wait" end
    local seeds, blocks = invCount(o.seed), invCount(o.block)
    o.phase = o.phase or "panen"
    Pabrik.Phase = PHASE_NAME[o.phase]
    -- drop seed lebihan (kapan saja)
    if o.drop and Pabrik.Drop and seeds >= Pabrik.DropAt and seeds > Pabrik.Keep
        and os.clock() >= (Pabrik.DropOffUntil or 0) then
        pabrikDrop(o.seed, seeds - Pabrik.Keep, o.live)
        return "drop"
    end

    if o.phase ~= "panen" and Pabrik.wantHarvest(o) then
        o.phase = "panen"
        Pabrik.Phase = "PANEN"
        Pabrik.Status = "Pohon siap, lanjut panen"
    end

    if o.phase == "panen" then
        -- 1x panen bisa kena beberapa pohon, jadi sisakan ruang ~20 item
        if blocks >= CAP - 20 or seeds >= CAP - 20 then
            o.phase = "ambil"
            return "next"
        end
        FC = pabrikCfg(o, true, false)
        local r = fieldStep()
        if r == "idle" then
            o.readyCheckAt = 0 -- target yang baru dilewati harus dibaca ulang
            if (o.readyCount or 0) > 0 then
                -- Jalur belum tersedia: beri fase lain kesempatan, lalu cek lagi.
                o.harvestRetryAt = os.clock() + 1
                Reach = nil
            end
            o.idleAt = os.clock()
            o.phase = "ambil"
            return "next"
        end
        return r
    end

    if o.phase == "ambil" then
        local r = Pabrik.takeBlocks(o)
        if r == "harvest" then o.phase = "panen"; return "next" end
        if r == "cancelled" then return "wait" end
        if r == "picked" then return "take" end
        if r == "waiting" then
            waitAuto(200)
            return "wait"
        end
        o.phase = "break"
        return "next"
    end

    if o.phase == "break" then
        local want
        if o.breakMode == "always" then
            want = blocks > 0 and seeds < CAP
        else -- mode produksi: break hanya untuk dapat seed awal
            local _, nxt = readyTreeCount(o.whole)
            want = blocks > 0 and seeds < BOOT_SEEDS and nxt == nil
        end
        if want and breakReady() then
            local ok, why = pabrikBreak(o)
            if ok then
                if why == "harvest" then
                    o.phase = "panen"
                    return "next"
                end
                o.phase = "tanam"
                return "break"
            end
        end
        o.phase = "tanam"
        return "next"
    end

    if o.phase == "tanam" then
        if seeds > 0 then
            FC = pabrikCfg(o, false, true)
            local r = fieldStep()
            if r == "harvest" then o.phase = "panen"; return "next" end
            if r ~= "idle" then return r end
        end
        o.plantAt = os.clock()
        o.takeCheckAt = os.clock() + 1
        o.phase = "tunggu"
        return "next"
    end

    -- tunggu
    local n, nxt = readyTreeCount(o.whole)
    if o.breakMode == "always" and blocks > 0 and seeds < CAP and breakReady() then
        o.phase = "ambil"
        return "next"
    end
    if (seeds > 0 and os.clock() - (o.plantAt or 0) > 10)
        or (blocks < CAP and os.clock() >= (o.takeCheckAt or 0)) then
        -- Drop block yang masih di world diperiksa sebelum break / tanam lagi.
        o.takeCheckAt = os.clock() + 1
        o.phase = "ambil"
        return "next"
    end
    return "idle", nxt, n
end

local function waitText(sec)
    sec = math.max(0, math.ceil(sec or 0))
    if sec >= 60 then return ("%dm %dd"):format(sec // 60, sec % 60) end
    return sec .. " dtk"
end

function Pabrik.harvestStatus()
    if not Refs.World then return "Belum masuk world" end
    if not Refs.Trees then return "Waktu pohon belum terbaca" end
    local n, _, first, missing = readyTreeCount(Pabrik.WholeWorld)
    local suffix = (missing or 0) > 0 and (" | waktu %d pohon belum terbaca"):format(missing) or ""
    if not first then return "Belum ada waktu pohon terbaca" .. suffix end
    local remaining = math.max(0, first.at - workspace:GetServerTimeNow())
    local status = n > 0 and (n .. " pohon READY") or ("siap " .. waitText(remaining))
    return ("%s | acuan (%d,%d) %s%s"):format(status, first.x, first.y, itemName(first.id), suffix)
end

local function pabrikLoop(runId)
    local function live() return Pabrik.Running and alive() and Pabrik.RunId == runId end
    local o = { seed = Pabrik.SeedId, block = Pabrik.BlockId, drop = true, breakMode = "always", live = live }
    while live() do
        task.wait()
        o.whole = Pabrik.WholeWorld
        local here = Guard.worldName()
        if not Pabrik.Traveling and Pabrik.Home ~= "" and here ~= Pabrik.Home then
            Pabrik.Status = "Bukan di world pabrik (" .. Pabrik.Home .. "), menunggu..."
            task.wait(2)
            continue
        end
        local r, nextReady, nReady = pabrikStep(o)
        if r ~= "idle" then o.stuckAt = nil end
        if r == "idle" then
            local seeds, blocks = invCount(o.seed), invCount(o.block)
            if not nextReady and (nReady or 0) == 0 and seeds <= 0 and blocks <= 0
                and not o.takePending and not o.takeUnreadable then
                if Pabrik.stop then Pabrik.stop("Seed & block habis, tidak ada pohon tumbuh") end
                break
            end
            if (nReady or 0) > 0 then
                -- ada pohon siap tapi tidak terjangkau: lama-lama reset daftar lewati & jalur
                o.stuckAt = o.stuckAt or os.clock()
                if os.clock() - o.stuckAt > 30 then
                    o.stuckAt = nil
                    table.clear(Pabrik.Skip)
                    table.clear(BadEdge)
                    Reach = nil
                end
            end
            if seeds >= CAP - 20 and not (Pabrik.Drop and Pabrik.pointSet()) then
                Pabrik.Status = ("Seed hampir penuh (%d): atur titik drop & nyalakan Auto drop seed"):format(seeds)
            elseif (nReady or 0) > 0 then
                Pabrik.Status = nReady .. " pohon siap belum terjangkau, dicoba lagi"
            elseif seeds <= 0 and blocks <= 0 and (o.takePending or o.takeUnreadable) then
                Pabrik.Status = o.takeStatus or "Menunggu block hasil panen yang bisa diambil"
            elseif nextReady then
                Pabrik.Status = "Menunggu pohon siap ±" .. waitText(nextReady)
            elseif blocks > 0 and (Pabrik.BreakX < 0 or next(Pabrik.Tiles) == nil) then
                Pabrik.Status = "Ada block tapi posisi / tile break belum diatur"
            elseif seeds > 0 then
                Pabrik.Status = "Dirt Farm penuh, menunggu"
            else
                Pabrik.Status = "Menunggu..."
            end
            if not waitAuto(250) then break end
        end
    end
    releaseInput()
end

function Pabrik.stop(reason)
    Pabrik.Running = false
    Pabrik.Traveling = false
    if State.Override then State.Running = false end
    autoEnd()
    releaseInput()
    Pabrik.Status = reason or "Dihentikan"
    if UI.PabrikToggle then pcall(function() UI.PabrikToggle:Set(false) end) end
    if reason then
        notify("Pabrik", reason, 5)
        if not string.find(reason, "^Dihentikan") then Hook.send("pabrik", "Pabrik berhenti: " .. reason) end
    end
end

function Pabrik.start()
    if Pabrik.Running then return end
    local err
    local block = blockOfSeed(Pabrik.SeedId)
    if not Refs.World then
        err = "Data world belum ketemu. Tekan 'Hubungkan ke game'"
    elseif not OrigIsDown and not AutoInput.bindMenu() then
        err = AutoInput.Error or "Kontrol gerak game belum terhubung"
    elseif not playerState() then
        err = "Kamu belum masuk world"
    elseif not Pabrik.SeedId then
        err = "Pilih seed pabrik dulu"
    elseif not block then
        err = "Block dari seed ini tidak ketemu"
    elseif not Pabrik.WholeWorld and #landRows() == 0 then
        err = "Atur Dirt Farm dulu (tab Dirt Farm)"
    end
    if err then
        notify("Pabrik", err, 4)
        if UI.PabrikToggle then pcall(function() UI.PabrikToggle:Set(false) end) end
        return
    end
    if State.Running and not State.Override then stopFarm("Dihentikan karena Pabrik dimulai") end
    if Clear.Running then stopClear("Dihentikan karena Pabrik dimulai") end
    if Farmer.Running then stopFarmer("Dihentikan karena Pabrik dimulai") end
    if Splice.Running and Splice.stop then Splice.stop("Dihentikan karena Pabrik dimulai") end
    if not Refs.Trees then findTreeRefs() end
    Pabrik.BlockId = block
    Pabrik.Home = Guard.worldName()
    table.clear(Pabrik.Skip)
    table.clear(Pabrik.Row)
    table.clear(BadEdge)
    Pabrik.DropOffUntil, Pabrik.BreakFailUntil = 0, 0
    Pabrik.Running = true
    Pabrik.RunId = (Pabrik.RunId or 0) + 1
    Pabrik.Status = "Mulai: panen ready -> ambil block -> break -> tanam"
    autoBegin()
    if UI.PabrikToggle then pcall(function() UI.PabrikToggle:Set(true) end) end
    local id = Pabrik.RunId
    task.spawn(function()
        local ok, e = pcall(pabrikLoop, id)
        if not ok then
            warn("[Xoercy.net] Pabrik error: " .. tostring(e))
            if Pabrik.Running then Pabrik.stop("Error: " .. tostring(e)) end
        end
    end)
end

---------------------------------------------------------------------
-- BANGUN LAHAN
---------------------------------------------------------------------
-- Cara kerja (sama seperti bikin farm manual di world baru yang penuh tanah):
--   1. GALI    : dari permukaan sampai bawah (tepat di atas bedrock), seperti ular.
--                Celah 1 tile di atas tiap baris digali (tempat pohon & jalan), ujung kiri
--                & kanan dibuka bergantian jadi tangga, background tanah ikut dipecah.
--                Tanah di baris lahan dibiarkan = sudah jadi lahan.
--   2. PASANG  : baris yang masih kosong (di atas permukaan) dipasang dari BAWAH ke atas.
--                Block pertama dipasang dari ujung tangga, lalu baris itu jadi jembatan:
--                berdiri di ujungnya, pasang block ke depan satu-satu, maju, sampai ujung.
--   3. PRODUKSI: block habis -> ambil dulu drop block sisa galian di lahan, lalu tanam 1 baris,
--                pasang-pecah block di KANAN karakter untuk dapat seed (seperti Pabrik),
--                collect, panen. Sampai 190 block -> lanjut pasang, sisakan 10 block.
--   4. BERSIH  : semua drop yang tertinggal di lahan dicari (scan) lalu didatangi pakai A*.
local BuildFail = {}

local function overlapsPlayer(x, y, s)
    return x + 1 > s.x - 0.3 and x < s.x + 0.3 and y + 1 > s.y - 0.95 and y < s.y
end

local function placeBuild(t, s)
    local id = Build.Putting and Build.PutId or Build.BlockId
    if invCount(id) <= (Build.Reserve or 0) or overlapsPlayer(t.x, t.y, s) then return false end
    if not placeOk(t.x, t.y) then
        skipTile(Build.Skip, t.idx, 120)
        return false
    end
    sendSetTile("fg", t.x, t.y, id)
    pcall(function() Refs.Inv:remove(id, 1) end)
    Build.Placed += 1
    Build.Status = ("Pasang %s (%d,%d)"):format(itemName(id), t.x, t.y)
    return true
end

function Build.margin() return Land.Picture and math.clamp(math.floor(Land.Margin), 1, 4) or 0 end

-- Rencana lahan: baris, kolom block & lubang tangga tiap baris
function Build.plan()
    local w = Refs.World
    if not w then return nil end
    local rows = landRows()
    if #rows == 0 then return nil end
    local W = w.w
    local P = {
        rows = rows, K = #rows, W = W,
        x0 = math.clamp(math.floor(math.min(Land.X0, Land.X1)), 0, W - 1),
        x1 = math.clamp(math.floor(math.max(Land.X0, Land.X1)), 0, W - 1),
        cols = {}, isLand = {}, holes = {},
    }
    for k = 1, #rows do
        local cols = landCols(k - 1)
        local set = {}
        for _, x in ipairs(cols) do set[x] = true end
        local holes = {}
        for x = P.x0, P.x1 do
            if not set[x] then holes[#holes + 1] = x end
        end
        P.cols[k], P.isLand[k], P.holes[k] = cols, set, holes
    end
    return P
end

-- Permukaan tanah asli: baris pertama yang dia & baris bawahnya sebagian besar padat
function Build.findSurface(P)
    local w = Refs.World
    local span = P.x1 - P.x0 + 1
    local function full(y)
        local n = 0
        for x = P.x0, P.x1 do
            local it = ItemDB[fgIdAt(x, y)]
            if it and it.solid and it.kind ~= "seed" then n += 1 end
        end
        return n * 2 > span
    end
    for y = math.max(0, P.rows[1] - 1), w.h - 2 do
        if full(y) and full(y + 1) then return y end
    end
    return math.huge
end

-- Yang masih harus digali di tile ini: "fg" (tanah / batu / lava), "bg" (background tanah), nil = beres.
-- Pohon & benda tidak padat dibiarkan.
function Build.carveLayer(x, y, W)
    if Build.stashed(x, y) then return nil end
    local fg = fgIdAt(x, y)
    if fg ~= 0 then
        local it = ItemDB[fg]
        if it and it.kind ~= "seed" and (it.solid or it.deadly or it.hurts or it.laser or Build.isLava(fg))
            and canBreak(fg) then return "fg" end
        return nil
    end
    if y >= (Build.Surface or math.huge) or Build.Carved[y * W + x] then
        local bg = tileAt("bg", x, y)
        if bg and bg ~= 0 and canBreak(bg) then return "bg" end
    end
    return nil
end

-- Urutan gali seperti ular, dari atas ke bawah (hanya tile yang masih perlu digali):
--   celah baris ke-1 kiri -> kanan, turun lewat lubang ujung kanan,
--   celah baris ke-2 kanan -> kiri, turun lewat lubang ujung kiri, dst.
--   Lubang di ujung awal dibuka dari celah di bawahnya (supaya tidak terperosok).
--   Lantai lahan di dalam tanah yang bolong (gua) / lava ditambal block sambil lewat.
function Build.carveList(P)
    local W, list = P.W, {}
    local pass, direction
    local function add(x, y, kind)
        if y >= 0 and not Build.stashed(x, y) and Build.carveLayer(x, y, W) then
            list[#list + 1] = { x = x, y = y, idx = y * W + x, kind = kind, pass = pass, dir = direction }
        end
    end
    local surf = Build.Surface or math.huge
    local canFill = Build.BlockId ~= nil and invCount(Build.BlockId) > 0
    local function fill(x, y)
        if y < surf then return end
        local id = fgIdAt(x, y)
        local need = false
        if id == 0 then
            need = canFill
        elseif not Build.done(x, y) then
            local it = ItemDB[id]
            need = it ~= nil and it.kind ~= "seed" and (it.deadly or it.hurts or it.laser or Build.isLava(id))
                and canBreak(id) and true or false
        end
        if need then list[#list + 1] = { x = x, y = y, idx = y * W + x, kind = "fill", pass = pass, dir = direction } end
    end
    for k = 1, P.K do
        local y = P.rows[k]
        local d = ((k - 1) % 2 == 0) and 1 or -1
        if Land.Picture then d *= (Build.FirstDir or 1) end
        pass, direction = k, d
        local up = nil -- lubang ujung awal baris di atasnya, dibuka dari celah ini
        if not Land.Picture and k > 1 and #P.holes[k - 1] > 0 then
            local ph = P.holes[k - 1]
            up = (d == -1) and ph[1] or ph[#ph]
        end
        local a, b = P.x0, P.x1
        if d == -1 then a, b = P.x1, P.x0 end
        local L = P.isLand[k]
        for x = a, b, d do
            if L[x] then fill(x, y) end -- lantai dulu, baru celah di atasnya
            add(x, y - 1, "gap")
            if x == up then add(x, P.rows[k - 1], "hole") end
        end
        -- lubang ujung akhir baris ini = jalan turun ke celah baris bawahnya
        if Land.Picture then
            -- semua tile di kedua ujung baris ini ikut dipecah
            local h = P.holes[k]
            for i = (d == 1) and 1 or #h, (d == 1) and #h or 1, d do add(h[i], y, "hole") end
        elseif k < P.K and #P.holes[k] > 0 then
            local h = P.holes[k]
            add((d == 1) and h[#h] or h[1], y, "hole")
        end
    end
    return list
end

-- Lava/bahaya di area Dirt Farm didahulukan, termasuk lava di lantai.
-- Seed dan item yang dilindungi tidak masuk daftar ini.
function Build.isLava(id)
    local it = ItemDB[id]
    if not it or it.kind == "seed" or not canBreak(id) then return false end
    local name = string.lower(tostring(it.name or ""))
    return (it.lava or it.deadly or it.hurts or it.laser
        or string.find(name, "lava", 1, true) or string.find(name, "magma", 1, true)) and true or false
end

function Build.lavaTarget(P, s)
    local w = Refs.World
    P, s = P or Build.ActivePlan, s or playerState()
    if not w or not P or not s or s.dead or not s.grounded then return nil end
    local R, cy = punchReach() - 0.08, s.y - 0.475
    local best, distance
    for y = math.max(0, P.rows[1] - 1, floor(cy - R - 0.5)),
        math.min(w.h - 1, P.rows[P.K], floor(cy + R + 0.5)) do
        for x = math.max(P.x0, floor(s.x - R - 0.5)), math.min(P.x1, floor(s.x + R + 0.5)) do
            if stateReaches(s, x, y, R) and Build.isLava(fgIdAt(x, y)) and canWorkAt(x, y) then
                local foot = floor(s.y + 0.01)
                local under = y == foot and x >= floor(s.x - 0.3) and x <= floor(s.x + 0.3 - 0.0001)
                local drop = 0
                if under then drop = fallAfterBreak(s, x, foot) end
                if not under or (drop ~= nil and drop <= 3) then
                    local dx, dy = x + 0.5 - s.x, y + 0.5 - cy
                    local d = dx * dx + dy * dy
                    if not distance or d < distance then
                        best, distance = { x = x, y = y, idx = y * w.w + x, kind = "lava" }, d
                    end
                end
            end
        end
    end
    return best
end

-- Jeda dipakai sebelum pukulan berikutnya, tanpa menambah jeda sesudah tile
-- selesai. Tunggu balasan singkat agar tile yang hilang terlambat tetap dihitung.
function Build.punch(x, y, includeBg, live)
    live = live or function() return Build.Running end
    local w = Refs.World
    local function valid() return live() and alive() and Refs.World == w end
    if not w or not valid() then return nil, "stop" end
    local layer = fgIdAt(x, y) ~= 0 and "fg" or "bg"
    local id = tileAt(layer, x, y)
    if not id or id == 0 or (layer == "bg" and not includeBg) then return "changed" end
    while valid() and os.clock() < (Build.NextPunchAt or 0) do
        local lava = Build.lavaTarget()
        if lava and (lava.x ~= x or lava.y ~= y) and not Build.isLava(id) then return nil, "lava" end
        task.wait(math.min(0.025, Build.NextPunchAt - os.clock()))
    end
    if not valid() then return nil, "stop" end
    if tileAt(layer, x, y) ~= id then return "changed" end
    local s = playerState()
    if not s or s.dead or not s.grounded or not stateReaches(s, x, y, punchReach() - 0.08) then
        return nil, "range"
    end
    if not canWorkAt(x, y) then return nil, "permission" end
    local lava = Build.lavaTarget()
    if lava and (lava.x ~= x or lava.y ~= y) and not Build.isLava(id) then return nil, "lava" end
    if type(Refs.Punch) ~= "function" then
        Build.Status = "Fungsi pukul game belum terbaca; tekan Hubungkan ke game"
        return nil, "punch"
    end
    local before = State.Broken
    local result = tryBreak(x, y, includeBg)
    if not result then Build.Status = State.LastAction or "Pukulan game gagal; tekan Hubungkan ke game" end
    Build.NextPunchAt = os.clock() + math.max(200, Build.PunchMs or 200) / 1000
    if result == "hit" then
        while valid() and tileAt(layer, x, y) == id and os.clock() < Build.NextPunchAt do
            task.wait(math.min(0.025, Build.NextPunchAt - os.clock()))
        end
        if not valid() then return nil, "stop" end
        if tileAt(layer, x, y) ~= id then
            if State.Broken == before then
                State.Broken += 1
                Drops.brokeAt[x .. "," .. y] = os.clock()
            end
            result = "broke"
        end
    end
    return result
end

function Build.lavaStep(P, live)
    local t = Build.lavaTarget(P)
    if not t then return false end
    if skipped(Build.LavaSkip, t.idx) then
        Build.Status = "Lava masih ada; menunggu pukulan game bisa dicoba lagi"
        waitAuto(100)
        return true
    end
    Build.Status = ("Prioritas lava: %s (%d,%d)"):format(itemName(fgIdAt(t.x, t.y)), t.x, t.y)
    local world, dug = Refs.World, Build.Dug
    local result = Build.carveTile(t, live, true)
    if (result == "done" or result == "fall") and Refs.World == world and Build.Dug > dug
        and not Build.isLava(fgIdAt(t.x, t.y)) then
        Build.LavaCleared = (Build.LavaCleared or 0) + 1
    elseif result == "skip" then
        skipTile(Build.LavaSkip, t.idx, 1)
    end
    return true
end

-- Jalan (A*) ke tempat yang menjangkau salah satu target.
-- maxY = tempat berdiri tidak boleh lebih bawah dari ini, noSelf = jangan berdiri di tile target.
-- Hasil: "move" | "nopath" | "wait"
function Build.goNear(targets, R, maxY, noSelf)
    local w = Refs.World
    local s = playerState()
    if not w or not s then return "wait" end
    if Build.lavaTarget() then return "wait" end
    if Build.Teleport and Land.Picture and (Build.TpFails or 0) < 3 then -- teleport ke tempat yang menjangkau
        for _, t in ipairs(targets) do
            local spot = Build.spotFor(t.x, t.y, R, noSelf, maxY)
            if spot and floor(s.x) == spot.x and floor(s.y - 0.475) == spot.y then
                execWalk(spot.x, spot.y) -- rapikan ke tengah tile
                local c = playerState()
                if c and stateReaches(c, t.x, t.y, punchReach() - 0.08) then return "move" end
                skipTile(Build.Skip, t.idx, 8) -- tetap tidak kena: kerjakan tile lain dulu
                return "move"
            elseif spot and Build.tp(spot.x, spot.y, function() return Build.Running end) then
                return "move"
            end
        end
    end
    local sx, sy = startNode(s)
    local goals = { maxY = maxY, noSelf = noSelf }
    for _, t in ipairs(targets) do goals[t.idx] = true end
    local f = targets[1]
    setMoveStatus(("Cari jalan A* ke (%d,%d)"):format(f.x, f.y))
    local path = astar(sx, sy, goals, f.x, f.y, R, false)
    if not path then
        releaseInput()
        return "nopath"
    end
    local fails = BuildFail[f.idx] or 0
    if #path == 0 then
        execWalk(sx, sy) -- sudah di tempat tapi belum terjangkau: rapikan ke tengah tile
        fails += 1
    else
        local ok, why = followPath(path, function()
            return not Build.Running or not alive() or Refs.World ~= w or Build.lavaTarget() ~= nil
        end)
        if why == "cancelled" then releaseInput(); return "wait" end
        if not ok then fails += 1 else fails = 0 end
    end
    releaseInput()
    if fails >= 4 then
        fails = 0
        for _, t in ipairs(targets) do skipTile(Build.Skip, t.idx, 30) end
    end
    BuildFail[f.idx] = (fails > 0) and fails or nil
    return "move"
end

-- Pukul 1 tile sampai bersih (block dulu, lalu background).
-- Hasil: "done" | "fall" (karakter jatuh) | "skip" | "stop"
function Build.carveTile(t, live, onlyFg)
    local w = Refs.World
    if not w then return "stop" end
    local hits, maxHits = 0, nil
    while live() and alive() and Refs.World == w do
        if onlyFg and not Build.isLava(fgIdAt(t.x, t.y)) then return "done" end
        local lava = Build.lavaTarget()
        if not onlyFg and lava and (lava.x ~= t.x or lava.y ~= t.y) then return "lava" end
        local layer = onlyFg and "fg" or Build.carveLayer(t.x, t.y, Refs.World.w)
        if not layer then return "done" end
        local id = (layer == "fg") and fgIdAt(t.x, t.y) or (tileAt("bg", t.x, t.y) or 0)
        maxHits = maxHits or (hitsNeeded(id) * 3 + 6)
        local r, why = Build.punch(t.x, t.y, layer == "bg", live)
        if why == "lava" then return "lava" end
        if why == "stop" then return "stop" end
        if why == "range" then return "fall" end
        if r == nil then
            skipTile(Build.Skip, t.idx, 60)
            return "skip"
        end
        if r == "changed" then
            hits, maxHits = 0, nil
        elseif r == "broke" then
            if layer == "fg" then Build.Carved[t.idx] = true end
            Build.Dug += 1
            Build.Status = ("Gali %s (%d,%d)"):format(itemName(id), t.x, t.y)
            local bt = (Build.BreakTimes[t.idx] or 0) + 1
            Build.BreakTimes[t.idx] = bt
            if bt > 8 then -- server terus mengembalikan tile ini
                skipTile(Build.Skip, t.idx, 120)
                return "skip"
            end
            hits, maxHits = 0, nil
            local s = playerState()
            if not s or not s.grounded then
                return "fall"
            end
        else
            hits += 1
            Build.Status = ("Pukul %s (%d,%d)"):format(itemName(id), t.x, t.y)
            if hits > maxHits then
                skipTile(Build.Skip, t.idx, 45)
                return "skip"
            end
        end
        -- Build.punch menjaga cooldown bersama; tidak ada jeda tambahan di sini.
    end
    return "stop"
end

-- Lantai lahan bolong / lava: pecah dulu kalau perlu, lalu pasang block.
-- Hasil: "done" | "fall" | "skip" | "stop"
function Build.fillTile(t)
    local id = fgIdAt(t.x, t.y)
    if id ~= 0 and not Build.done(t.x, t.y) then
        Build.Status = ("Pecah %s di lantai (%d,%d)"):format(itemName(id), t.x, t.y)
        for _ = 1, 40 do
            local r, why = Build.punch(t.x, t.y, false)
            if why == "lava" then return "lava" end
            if why == "stop" then return "stop" end
            if why == "range" then return "fall" end
            if r == nil then
                skipTile(Build.Skip, t.idx, 60)
                return "skip"
            end
            if r == "broke" then break end
            if fgIdAt(t.x, t.y) == 0 then break end
        end
        local cur = playerState()
        if not cur or not cur.grounded then return "fall" end
    end
    if fgIdAt(t.x, t.y) == 0 then
        local cur = playerState()
        if not cur or invCount(Build.BlockId) <= 0 or not placeBuild(t, cur) then
            skipTile(Build.Skip, t.idx, 30)
            return "skip"
        end
        Build.Status = ("Tambal lantai Dirt Farm (%d,%d)"):format(t.x, t.y)
        if not waitAuto(State.PlaceMs) then return "stop" end
    end
    return "done"
end

-- 1 langkah gali. Hasil: "work" | "move" | "wait" | "none"
function Build.carveStep(P, list, live)
    Build.ActivePlan = P
    local w = Refs.World
    local s = playerState()
    if not w or not s or s.dead then
        releaseInput()
        task.wait(0.5)
        return "wait"
    end
    if not s.grounded then
        releaseInput()
        Move.airCheck(s)
        task.wait()
        return "wait"
    end
    Move.AirAt = nil
    releaseInput()
    if Build.lavaStep(P, live) then return "work" end
    local R = punchReach() - 0.08
    local now = os.clock()
    local route = Build.Route
    if not route or route.world ~= w or route.x0 ~= P.x0 or route.x1 ~= P.x1 or route.lastY ~= P.rows[P.K] then
        route = { world = w, x0 = P.x0, x1 = P.x1, lastY = P.rows[P.K], pass = 1 }
        Build.Route = route
    end
    local prevPass = route.dirPass
    local pass, firstPass
    for _, t in ipairs(list) do
        if not skipped(Build.Skip, t.idx, now) and (t.kind == "fill" or Build.carveLayer(t.x, t.y, P.W)) then
            local p = t.pass or 1
            if not firstPass or p < firstPass then firstPass = p end
            if p >= route.pass and (not pass or p < pass) then pass = p end
        end
    end
    pass = pass or firstPass
    if not pass then return "none" end
    route.pass = pass
    if route.dirPass ~= pass then
        -- baris baru: ambil dulu drop yang tertinggal di baris sebelumnya
        if Land.Picture and prevPass and P.rows[prevPass] then
            route.dirPass, route.dir = pass, nil
            Build.pickLevel(P, prevPass, live)
            return "work"
        end
        route.dirPass, route.dir = pass, nil
    end
    if not route.dir then -- mulai dari ujung yang paling dekat dengan karakter
        local lo, hi = math.huge, -math.huge
        for _, t in ipairs(list) do
            if (t.pass or 1) == pass then lo, hi = math.min(lo, t.x), math.max(hi, t.x) end
        end
        route.dir = (abs(hi + 0.5 - s.x) < abs(lo + 0.5 - s.x)) and -1 or 1
    end
    local pending, near = {}, {}
    for _, t in ipairs(list) do
        if (t.pass or 1) == pass and not skipped(Build.Skip, t.idx, now) then
            pending[#pending + 1] = t
            if stateReaches(s, t.x, t.y, R) then near[#near + 1] = t end
        end
    end
    -- Selesaikan semua tile terjangkau di lintasan ini. Target jauh di awal
    -- daftar tidak lagi memaksa balik ke ujung baris sebelum bekerja di sini.
    local did = 0
    if Land.Picture then
        local d = route.dir
        table.sort(near, function(a, b)
            if a.x ~= b.x then return a.x * d < b.x * d end
            return a.y < b.y
        end)
    end
    for _, t in ipairs(near) do
        if did >= 12 or not live() or not alive() or Refs.World ~= w then break end
        if Build.lavaStep(P, live) then return "work" end
        if not skipped(Build.Skip, t.idx, now) then
            local cur = playerState()
            if not cur or cur.dead or not cur.grounded or not stateReaches(cur, t.x, t.y, R) then break end
            if t.kind == "fill" and overlapsPlayer(t.x, t.y, cur) then
                skipTile(Build.Skip, t.idx, 0.5) -- rapikan posisi sesudah target lain selesai
            elseif not canWorkAt(t.x, t.y) then
                skipTile(Build.Skip, t.idx, 300) -- dikunci orang lain
            elseif t.kind == "fill" then
                did += 1
                if Build.fillTile(t) ~= "done" then break end
            else
                -- block pijakan sendiri: pecah hanya kalau jatuhnya pendek & aman
                local foot = floor(cur.y + 0.01)
                if t.y == foot and t.x >= floor(cur.x - 0.3) and t.x <= floor(cur.x + 0.3 - 0.0001) then
                    local d = fallAfterBreak(cur, t.x, foot)
                    if d == nil or d > 3 then
                        skipTile(Build.Skip, t.idx, 20)
                        -- tile lain dalam jangkauan tetap boleh dikerjakan
                    else
                        did += 1
                        if Build.carveTile(t, live) ~= "done" then break end
                    end
                else
                    did += 1
                    if Build.carveTile(t, live) ~= "done" then break end
                end
            end
        end
    end
    if did > 0 then return "work" end
    if not live() or not alive() or Refs.World ~= w then return "wait" end
    local cur = playerState() or s
    local dir = pending[1] and pending[1].dir or 1
    if Land.Picture then dir = route.dir end
    table.sort(pending, function(a, b)
        if a.x ~= b.x then return a.x * dir < b.x * dir end -- satu arah sampai ujung
        if a.y ~= b.y then return a.y < b.y end
        return a.kind == "fill" and b.kind ~= "fill"
    end)
    local goals = {}
    for _, t in ipairs(pending) do
        if not skipped(Build.Skip, t.idx) and #goals < 8 then goals[#goals + 1] = t end
    end
    if #goals == 0 then return "none" end
    local r = Build.goNear(goals, math.min(punchReach(), buildReach()) - 0.35, nil, goals[1].kind == "fill")
    if r == "nopath" then
        -- Kelompok ini saja ditunda; jangan tandai seluruh baris gagal.
        for _, t in ipairs(goals) do skipTile(Build.Skip, t.idx, 5) end
        return "move"
    end
    return r
end

-- Tile masuk baris: block di samping lubang tangga (block pertama baris dipasang dari sini)
function Build.entries(P, k)
    local e = {}
    local holes, L = P.holes[k], P.isLand[k]
    if #holes == 0 then
        e[P.x0], e[P.x1] = true, true
    else
        for _, h in ipairs(holes) do
            if L[h - 1] and L[h - 2] then e[h - 1] = true end
            if L[h + 1] and L[h + 2] then e[h + 1] = true end
        end
    end
    return e
end

-- 1 langkah pasang: baris paling BAWAH yang belum lengkap dulu, naik ke atas.
-- Baris yang sedang dipasang jadi jembatan: berdiri di atasnya lalu pasang ke depan.
-- Hasil: "work" | "move" | "wait" | "none"
function Build.placeStep(P)
    Build.ActivePlan = P
    local w = Refs.World
    local s = playerState()
    if not w or not s or s.dead then
        releaseInput()
        task.wait(0.5)
        return "wait"
    end
    if not s.grounded then
        releaseInput()
        Move.airCheck(s)
        task.wait()
        return "wait"
    end
    Move.AirAt = nil
    releaseInput()
    if Build.lavaStep(P, function() return Build.Running end) then return "work" end
    local W = P.W
    local R = buildReach() - 0.08
    local now = os.clock()
    local k, T = nil, nil
    for kk = P.K, 1, -1 do
        local y = P.rows[kk]
        local list = {}
        for _, x in ipairs(P.cols[kk]) do
            local idx = y * W + x
            if not Build.done(x, y) and not skipped(Build.Skip, idx, now) then
                list[#list + 1] = { x = x, y = y, idx = idx }
            end
        end
        if #list > 0 then
            k, T = kk, list
            break
        end
    end
    if not k then return "none" end
    local y = P.rows[k]
    local px = s.x
    table.sort(T, function(a, b) return abs(a.x + 0.5 - px) < abs(b.x + 0.5 - px) end)
    local _, sy = startNode(s)
    local onRow = sy <= y - 1 -- berdiri di atas baris ini (jembatan)
    local under = Build.Under[k] ~= nil and now < Build.Under[k]
    local entry = Build.entries(P, k)
    local hasAny = false
    for _, x in ipairs(P.cols[k]) do
        if Build.done(x, y) then
            hasAny = true
            break
        end
    end

    -- pasang yang terjangkau, yang paling dekat dulu (maks 2 per langkah)
    local done = 0
    for _, t in ipairs(T) do
        if done >= Build.Burst then break end
        local cur = playerState()
        if not cur or not cur.grounded then break end
        if stateReaches(cur, t.x, t.y, R) and (onRow or under or entry[t.x]) then
            if fgIdAt(t.x, t.y) ~= 0 then
                -- tile lahan berisi pohon / lava / hiasan: pecah dulu
                if not canWorkAt(t.x, t.y) then
                    skipTile(Build.Skip, t.idx, 300)
                else
                    Build.Status = ("Bersihkan tile Dirt Farm (%d,%d)"):format(t.x, t.y)
                    local broke = false
                    for _ = 1, 40 do
                        local r, why = Build.punch(t.x, t.y, false)
                        if why == "lava" then return "work" end
                        if why == "stop" or why == "range" then return "wait" end
                        if r == nil then break end -- tidak bisa dipecah (lock, pintu, dll)
                        if r == "broke" then
                            broke = true
                            break
                        end
                    end
                    -- tidak bisa dibersihkan: jangan didatangi ulang terus (bikin bolak-balik jauh)
                    if not broke then skipTile(Build.Skip, t.idx, 1800) end
                    waitNearDrops(0.15)
                end
                return "work"
            end
            if placeBuild(t, cur) then
                done += 1
                if entry[t.x] then Build.Under[k] = nil end
                task.wait(0.03)
            elseif invCount(Build.BlockId) <= (Build.Reserve or 0) then
                break
            end
        end
    end
    if done > 0 then
        if not waitAuto(State.PlaceMs) then return "wait" end
        return "work"
    end
    if invCount(Build.BlockId) <= (Build.Reserve or 0) then return "none" end

    local RR = buildReach() - 0.35
    -- naik ke baris ini lalu pasang ke depan (baris jadi jembatan)
    if hasAny and not under then
        local r = Build.goNear(T, RR, y - 1, true)
        if r ~= "nopath" then return r end
        Build.Under[k] = now + 60 -- tidak bisa naik ke baris ini: sementara pasang dari bawah
        under = true
    end
    -- belum ada pijakan: ke ujung tangga, pasang block pertama baris dari sana
    if not under then
        local E = {}
        for _, t in ipairs(T) do
            if entry[t.x] then E[#E + 1] = t end
        end
        if #E > 0 then
            local r = Build.goNear(E, RR, nil, true)
            if r ~= "nopath" then return r end
        end
        Build.Under[k] = now + 60
    end
    local r = Build.goNear(T, RR, nil, true)
    if r == "nopath" then
        for _, t in ipairs(T) do skipTile(Build.Skip, t.idx, 30) end
        Build.Status = ("Baris y %d belum terjangkau, dilewati sebentar"):format(y)
        return "none"
    end
    return r
end

-- ---------- Produksi block (1 baris, seperti Pabrik) ----------
function Build.cfg(o, harvest, plant)
    return {
        run = o.live,
        harvest = harvest,
        plant = plant and invCount(o.seed) > 0,
        seed = o.seed,
        only = o.seed,           -- hanya panen pohon seed block ini
        skip = Build.FieldSkip,
        hms = Farmer.HarvestMs,
        pms = Farmer.PlantMs,
        area = inLandRect,       -- hanya pohon di lahan (baris per baris)
        plantSet = o.plantSet,   -- tanam hanya di baris produksi
        exclude = o.exclude,
        row = Build.Row,
        collect = true,
        status = function(t) Build.Status = t end,
        onHarvest = function() Build.Harvested += 1 end,
        onPlant = function() Build.Planted += 1 end,
    }
end

-- Baris produksi: baris lengkap tepat di bawah baris yang sedang dipasang
-- (kalau tidak ada: baris lengkap terdekat dengan karakter)
function Build.prodRow(P)
    local function complete(k)
        local y = P.rows[k]
        for _, x in ipairs(P.cols[k]) do
            if not Build.done(x, y) then return false end
        end
        return true
    end
    for k = P.K, 1, -1 do
        if not complete(k) then
            if k < P.K then return k + 1 end
            break
        end
    end
    local s = playerState()
    local best, bd = nil, nil
    for k = 1, P.K do
        if complete(k) then
            local d = s and abs(P.rows[k] - s.y) or k
            if not bd or d < bd then best, bd = k, d end
        end
    end
    return best
end

-- Tempat tanam baris produksi + posisi pasang-pecah.
-- Posisi break & grid lahan diatur (tab Lahan / Grid mode Lahan): pakai itu.
-- Belum diatur: otomatis berdiri dekat ujung kanan baris, block di KANAN karakter.
function Build.prodSpots(P, k)
    local W, y = P.W, P.rows[k]
    local gy = y - 1
    local o = { set = {} }
    local L = P.isLand[k]
    local skip = {}
    if Build.BreakX >= 0 and next(Build.Tiles) ~= nil then
        skip[Build.BreakY * W + Build.BreakX] = true -- jangan tanam di tempat berdiri & tile break
        for key in pairs(Build.Tiles) do
            local dx, dy = string.match(key, "^(-?%d+),(-?%d+)$")
            if dx then skip[(Build.BreakY + tonumber(dy)) * W + Build.BreakX + tonumber(dx)] = true end
        end
    else
        local bx = P.x1 - 3
        if gy >= 0 and bx > P.x0 and L[bx] and L[bx + 1] and Build.done(bx, y) and Build.done(bx + 1, y) then
            o.stand = { x = bx, y = gy }
            o.tile = { x = bx + 1, y = gy }
            skip[gy * W + bx], skip[gy * W + bx + 1] = true, true
        end
    end
    if gy >= 0 then
        for _, x in ipairs(P.cols[k]) do
            local idx = gy * W + x
            if not skip[idx] then o.set[idx] = true end
        end
    end
    return o
end

-- Sesi break produksi di posisi & grid lahan (mesin Auto Farm: multi tile, sentuh drop tiap putaran).
-- Berhenti kalau seed sudah cukup untuk mengisi baris, block habis, atau 8 dtk tidak ada aksi.
function Build.breakSession(o)
    if Build.lavaTarget() then return false end
    local s = playerState()
    if not s then return false end
    local hx, hy = startNode(s)
    if hx ~= Build.BreakX or hy ~= Build.BreakY then
        Build.Status = ("Jalan ke posisi break Dirt Farm (%d,%d)"):format(Build.BreakX, Build.BreakY)
        if not walkTo(Build.BreakX, Build.BreakY, 45, function() return not o.live() or Build.lavaTarget() ~= nil end) then
            if Build.lavaTarget() or not o.live() then return false end
            Build.Status = "Gagal jalan ke posisi break Dirt Farm, pakai posisi otomatis"
            return nil
        end
    end
    if not o.live() then return false end
    local before = invCount(o.seed)
    local want = math.max(1, Build.freeSpots(o))
    State.Override = { offsets = Build.Tiles, block = o.block, mode = "Place + Break", breakMs = Build.PunchMs or 200 }
    State.Quiet = true
    State.WaitingDrops, State.WorkReason = nil, nil
    table.clear(HitCount)
    table.clear(PlacedAt)
    State.Running = true
    State.RunId = (State.RunId or 0) + 1
    local id = State.RunId
    local lastActs, lastActAt = State.Placed + State.Broken, os.clock()
    task.spawn(function() -- pengawas sesi break
        while State.Running and State.RunId == id do
            task.wait(0.1)
            if not State.Running or State.RunId ~= id then break end
            local acts = State.Placed + State.Broken
            if acts ~= lastActs then lastActs, lastActAt = acts, os.clock() end
            if not o.live() or Build.lavaTarget() or invCount(o.seed) >= before + want or invCount(o.block) <= 0
                or (not Drops.WorkBusy and os.clock() - lastActAt > 8) then
                State.Running = false
            end
        end
    end)
    Build.Status = ("Break %s di posisi break Dirt Farm (%d,%d)"):format(itemName(o.block), Build.BreakX, Build.BreakY)
    local ok, e = pcall(farmLoop, id)
    if not ok then warn("[Xoercy.net] Break Dirt Farm error: " .. tostring(e)) end
    State.Running = false
    State.Override = nil
    State.Quiet = false
    return invCount(o.seed) > before
end

-- Tempat tanam yang masih kosong di baris produksi
function Build.freeSpots(o)
    local w = Refs.World
    if not w then return 0 end
    if not o.plantSet then
        local n, nxt = readyTreeCount(true, o.seed)
        return (n == 0 and nxt == nil) and 1 or 0
    end
    local n = 0
    for idx in pairs(o.plantSet) do
        local x, y = idx % w.w, idx // w.w
        if fgIdAt(x, y) == 0 and plantSpotOk(x, y, o.seed) then n += 1 end
    end
    return n
end

-- Pasang lalu pecah block di KANAN karakter untuk dapat seed (seperti Pabrik)
function Build.bootstrap(o)
    local w = Refs.World
    if not w or invCount(o.block) <= 0 or Build.lavaTarget() then return false end
    if Build.BreakX >= 0 and next(Build.Tiles) ~= nil then
        local r = Build.breakSession(o)
        if r ~= nil then return r end -- nil = tidak bisa ke posisi break: pakai cara otomatis
    end
    local spot = nil
    if o.stand then
        local s0 = playerState()
        local hx, hy = nil, nil
        if s0 then hx, hy = startNode(s0) end
        if hx ~= o.stand.x or hy ~= o.stand.y then
            Build.Status = ("Jalan ke posisi pasang-pecah (%d,%d)"):format(o.stand.x, o.stand.y)
            if not walkTo(o.stand.x, o.stand.y, 45, function() return not o.live() or Build.lavaTarget() ~= nil end) then o.stand = nil end
        end
        if o.stand and o.tile then
            local id = fgIdAt(o.tile.x, o.tile.y)
            if id == o.block or (id == 0 and placeOk(o.tile.x, o.tile.y)) then spot = o.tile end
        end
    end
    if Build.lavaTarget() or not o.live() then return false end
    local s = playerState()
    if not s or not s.grounded then return false end
    if not spot then
        local R = farmReach() - 0.08
        local ty = floor(s.y - 0.475)
        for _, dx in ipairs({ 1, 2, -1, -2 }) do -- kanan dulu
            local tx = floor(s.x) + dx
            local idx = ty * w.w + tx
            if tx >= 0 and tx < w.w and ty >= 0 and fgIdAt(tx, ty) == 0
                and not (o.plantSet and o.plantSet[idx]) and not (o.exclude and o.exclude[idx])
                and stateReaches(s, tx, ty, R) and not overlapsPlayer(tx, ty, s) and placeOk(tx, ty) then
                spot = { x = tx, y = ty }
                break
            end
        end
    end
    if not spot then return false end
    -- 1 sesi panjang (seperti Pabrik): pasang-pecah terus sampai seed cukup untuk mengisi
    -- semua tempat kosong di baris produksi, atau block habis. Tidak diselingi panen / tanam.
    local before = invCount(o.seed)
    local want = math.max(1, Build.freeSpots(o))
    for _ = 1, 300 do
        if not o.live() or Build.lavaTarget() or (invCount(o.block) <= 0 and fgIdAt(spot.x, spot.y) == 0) then break end
        if invCount(o.seed) >= before + want then break end
        if fgIdAt(spot.x, spot.y) == 0 then
            sendSetTile("fg", spot.x, spot.y, o.block)
            pcall(function() Refs.Inv:remove(o.block, 1) end)
            PlacedAt[spot.x .. "," .. spot.y] = os.clock()
            Build.Status = ("Pasang & pecah %s untuk dapat seed (%d,%d)"):format(itemName(o.block), spot.x, spot.y)
            if not waitAuto(State.PlaceMs) then break end
        end
        for _ = 1, 40 do
            if not o.live() then break end
            local r, why = Build.punch(spot.x, spot.y, false, o.live)
            if why == "lava" or why == "stop" or why == "range" then return false end
            if r == nil or r == "broke" then break end
        end
        -- tunggu drop muncul (datang dari server), lalu ambil dengan sentuhan: melangkah masuk lalu balik
        Drops.waitSpawn({ spot })
        local s2 = playerState()
        if s2 and s2.grounded then
            local hx, hy = startNode(s2)
            if not Drops.touch(spot, hx, hy) then waitNearDrops(0.3) end
        end
    end
    return invCount(o.seed) > before
end

-- 1 langkah produksi. Hasil: "work" | "move" | "wait" | "next" | "idle" (+ detik pohon siap, jumlah pohon siap)
-- Siklus berurutan (seperti Pabrik), tiap fase diselesaikan dulu, tidak saling potong:
--   PANEN : panen SEMUA pohon siap di lahan (baris per baris), hasilnya diambil   -> TANAM
--   TANAM : isi semua tempat kosong di baris produksi                              -> BREAK / TUNGGU
--   BREAK : seed habis & baris belum penuh: pasang-pecah di kanan karakter sampai
--           seed cukup untuk mengisi baris (atau block habis)                      -> TANAM
--   TUNGGU: tunggu pohon siap SEKALIGUS (tidak ada lagi yang siap dalam 20 dtk)   -> PANEN
function Build.produceStep(o)
    o.phase = o.phase or "panen"
    if o.phase == "panen" then
        FC = Build.cfg(o, true, false)
        local r = fieldStep()
        if r == "idle" then
            o.phase = "tanam"
            return "next"
        end
        return r
    end
    if o.phase == "tanam" then
        if invCount(o.seed) > 0 and Build.freeSpots(o) > 0 then
            FC = Build.cfg(o, false, true)
            local r = fieldStep()
            if r ~= "idle" then return r end
        end
        if not o.broke and Build.freeSpots(o) > 0 and invCount(o.seed) <= 0 and invCount(o.block) > 0 then
            o.phase = "break"
        else
            o.phase, o.broke = "tunggu", nil
        end
        return "next"
    end
    if o.phase == "break" then
        o.broke = true -- 1 sesi break tiap putaran
        o.bootAt = os.clock()
        Build.bootstrap(o)
        o.phase = "tanam"
        return "work"
    end
    -- TUNGGU
    local n, nxt = readyTreeCount(false, o.seed)
    if n > 0 and (nxt == nil or nxt > 20) then
        o.phase = "panen" -- pohon siap sekaligus
        return "next"
    end
    if n == 0 and nxt == nil and Build.freeSpots(o) > 0 and os.clock() - (o.retryAt or 0) > 10 then
        -- tidak ada pohon tumbuh sama sekali (break tadi tidak dapat seed): tanam / break lagi
        if invCount(o.seed) > 0 or (invCount(o.block) > 0 and os.clock() - (o.bootAt or 0) > 5) then
            o.retryAt = os.clock()
            o.phase = "tanam"
            return "next"
        end
    end
    return "idle", nxt, n
end

-- Bersihkan drop di dalam lahan PER BARIS (scan daftar drop game), seperti main manual:
--   baris terdekat dulu, disusuri dari ujung ke ujung tanpa berhenti (terambil sambil lewat),
--   lalu pindah ke baris sebelahnya. ids = nil (semua) atau { [id] = true }
-- Auto drop: item sudah penuh -> respawn (keluar-masuk world), drop di dekat tempat muncul
Build.Burst = 5       -- jumlah block sekali pasang
Build.DropAt = 200    -- drop kalau block / seed sudah sebanyak ini (0 = mati)
Build.KeepBlock = 100 -- block yang tetap disimpan kalau lahan masih perlu dipasang
Build.KeepSeed = 10   -- seed yang tetap disimpan untuk ditanam

function Build.nearSpot(d)
    local p = Build.DropSpot
    return p ~= nil and p.world == Guard.worldName() and abs(d.x - (p.x + 0.5)) <= 3 and abs(d.y - (p.y + 0.5)) <= 1.5
end

function Build.autoDrop(P, live, o)
    if Build.DropAt <= 0 or os.clock() < (Build.DropOffUntil or 0) then return false end
    local items = {}
    local function check(id, keep)
        if id and invCount(id) >= Build.DropAt then
            items[#items + 1] = { id = id, n = invCount(id) - keep }
        end
    end
    local need = Build.Info and Build.Info.need or 1
    check(Build.BlockId, need > 0 and Build.KeepBlock or 0)
    check(o.seed, Build.KeepSeed)
    if #items == 0 then return false end
    local home = Guard.worldName()
    if home == "" then return false end
    local _, hx, hy = Build.here()

    Build.Phase, Build.Status = "Auto drop", "Respawn untuk drop"
    releaseInput()
    Pabrik.Traveling = true
    goWorld(home, nil)
    local t0 = os.clock()
    while live() and os.clock() - t0 < 10 do
        local s = playerState()
        if s and not s.dead and s.grounded then break end
        task.wait(0.2)
    end
    Pabrik.Traveling = false
    if not live() or Guard.worldName() ~= home then
        Build.DropOffUntil = os.clock() + 60
        if Guard.worldName() ~= home then Build.stop("Gagal masuk lagi ke " .. home) end
        return true
    end

    local spot = Build.DropSpot
    if not spot or spot.world ~= home then
        spot = nil
        local _, sx, sy = Build.here()
        for _, dx in ipairs({ 6, -6, 5, -5, 4, -4, 3, -3 }) do
            if sx and live() and dx ~= Build.BadDx and walkTo(sx + dx, sy, 12, function() return not live() end) then
                spot = { world = home, x = sx + dx, y = sy, dx = dx }
                break
            end
        end
        Build.DropSpot = spot
    end
    if not spot then
        Build.DropOffUntil = os.clock() + 120
        Build.Status = "Tidak ada tempat drop di dekat spawn, dicoba lagi nanti"
        return true
    end
    local ok, why = dropTrip(items, live, function(t) Build.Status = t end, { world = "", x = spot.x, y = spot.y })
    if not ok then -- tile penuh / tidak bisa: cari tempat lain nanti
        Build.BadDx, Build.DropSpot = spot.dx, nil
        Build.DropOffUntil = os.clock() + 60
        warn("[Xoercy.net] Auto drop Dirt Farm: " .. tostring(why))
    end
    if live() and hx then walkTo(hx, hy, 45, function() return not live() end) end
    return true
end

function Build.sweep(P, live, ids, maxSec)
    if not Drops.list then return 0 end
    local x0, x1 = P.x0, P.x1 + 1
    local y0, y1 = math.max(0, P.rows[1] - 1), P.rows[P.K] + 1
    return Move.fetchDrops(function() return live() and not Build.lavaTarget(P) end, 999, function(d)
        return d.x >= x0 and d.x < x1 and d.y >= y0 and d.y < y1 and (not ids or ids[d.id] == true)
            and not Build.nearSpot(d)
    end, maxSec or 60)
end

function Build.stop(reason)
    Build.Running = false
    Build.AirJump = false
    if Pabrik.Running == false and State.Override then State.Running = false end
    autoEnd()
    releaseInput()
    Build.Phase = reason or "Dihentikan"
    if UI.BuildToggle then pcall(function() UI.BuildToggle:Set(false) end) end
    if reason then
        notify("Bangun Dirt Farm", reason, 5)
        if not string.find(reason, "^Dihentikan") then Hook.send("pabrik", "Bangun Dirt Farm: " .. reason) end
    end
end

local function buildLoop(runId)
    local function live() return Build.Running and alive() and Build.RunId == runId end
    local seed = seedOfBlock(Build.BlockId)
    local o = { seed = seed, block = Build.BlockId, live = live }
    local phase = nil
    local noneAt = nil
    while live() do
        task.wait()
        local P = Build.plan()
        if not P then
            Build.stop("Tidak ada baris Dirt Farm (cek X awal / X akhir / Y baris atas)")
            break
        end
        Build.ActivePlan = P
        if Build.lavaStep(P, live) then continue end
        if Build.autoDrop(P, live, o) then continue end
        if Build.Surface == nil then Build.Surface = Build.findSurface(P) end
        local carve = Build.carveList(P)
        local info = landInfo(Build.BlockId, P, carve)
        Build.Info = info
        Build.InfoAt = os.clock()

        -- 1) GALI dulu sampai bawah
        local r = "none"
        if #carve > 0 then
            Build.Reserve = 0
            Build.Phase = ("Gali: sisa %d tile"):format(#carve)
            r = Build.carveStep(P, carve, live)
            if r ~= "none" then noneAt = nil end
        end
        if r == "none" and #carve == 0 and not o.dugSwept then
            -- Ambil bahan hanya jika kurang. Jangan menyusuri seluruh world
            -- lalu kembali ke awal sebelum pemasangan yang sebenarnya sudah bisa jalan.
            o.dugSwept, o.sweptAt = true, os.clock()
            if invCount(Build.BlockId) < info.need then
                Build.Phase = "Ambil block sisa galian yang masih dibutuhkan"
                Build.sweep(P, live, { [Build.BlockId] = true }, 30)
            end
            continue
        end
        if r == "none" then
            local have = invCount(Build.BlockId)
            if info.need == 0 then
                -- tinggal tile gali yang dilewati: coba lagi sebentar
                if #carve > 0 then
                    noneAt = noneAt or os.clock()
                    local waited = os.clock() - noneAt
                    if waited < 45 then
                        Build.Status = #carve .. " tile gali belum terjangkau, dicoba lagi"
                        if waited > 20 and not o.carveReset then
                            o.carveReset = true
                            table.clear(Build.Skip)
                            table.clear(BuildFail)
                            table.clear(BadEdge)
                            Reach = nil
                        end
                        if not waitAuto(1000) then break end
                        continue
                    end
                end
                -- 4) BERSIH: ambil semua drop yang tertinggal di lahan
                Build.Phase = "Bersihkan drop di Dirt Farm (per baris)"
                Build.sweep(P, live, nil, 90)
                if not live() then break end
                if Build.lavaTarget(P) then continue end
                local note = (#carve > 0) and (", " .. #carve .. " tile gali dilewati") or ""
                Build.stop("Dirt Farm selesai (" .. info.done .. " block" .. note .. ")")
                if Build.ThenPabrik then
                    if not Pabrik.SeedId then Pabrik.SeedId = seed end
                    Pabrik.start()
                end
                break
            end
            local reserve = (have >= info.need or not seed) and 0 or Build.RESERVE
            if phase ~= "produksi" and have > reserve then
                -- 2) PASANG (sisakan block untuk produksi kalau masih kurang)
                phase = "pasang"
                Build.Reserve = reserve
                Build.Phase = ("Pasang Dirt Farm: sisa %d tile"):format(info.need)
                    .. ((reserve > 0) and (" (sisakan " .. reserve .. " block)") or "")
                local pr = Build.placeStep(P)
                if pr == "none" and invCount(Build.BlockId) > reserve then
                    Build.Status = "Sisa tile belum terjangkau / terhalang, dicoba lagi"
                    noneAt = noneAt or os.clock()
                    if os.clock() - noneAt > 20 then -- lama tidak ada yang bisa dipasang: reset & coba lagi
                        noneAt = nil
                        table.clear(Build.Skip)
                        table.clear(BuildFail)
                        table.clear(BadEdge)
                        table.clear(Build.Under)
                        Reach = nil
                    end
                    if not waitAuto(1500) then break end
                elseif pr ~= "none" then
                    noneAt = nil
                end
            elseif not seed then
                Build.stop(("Block habis, masih kurang %d (seed-nya tidak ketemu)"):format(info.need))
                break
            else
                -- 3) PRODUKSI
                if phase ~= "produksi" then
                    if os.clock() - (o.sweptAt or -1e9) > 120 then
                        -- ambil dulu drop yang tertinggal di lahan (block, seed & lainnya), per baris
                        o.sweptAt = os.clock()
                        Build.Phase = "Ambil drop sisa di Dirt Farm (per baris)"
                        Build.sweep(P, live, { [Build.BlockId] = true }, 30)
                        continue
                    end
                    phase = "produksi"
                    o.phase, o.rowK = nil, nil
                    notify("Bangun Dirt Farm", "Block habis, produksi 1 baris dulu", 4)
                end
                local target = math.min(CAP, info.need + Build.RESERVE)
                if have >= target then
                    phase = "pasang"
                    notify("Bangun Dirt Farm", "Block cukup (" .. have .. "), lanjut pasang", 4)
                else
                    if o.rowK and not P.rows[o.rowK] then o.rowK = nil end
                    if o.rowK == nil then
                        o.rowK = Build.prodRow(P) or false
                        table.clear(Build.Row)
                        if o.rowK then
                            local sp = Build.prodSpots(P, o.rowK)
                            o.plantSet, o.stand, o.tile, o.exclude = sp.set, sp.stand, sp.tile, nil
                        else -- belum ada baris lengkap: tanam di mana saja di luar tile lahan
                            o.plantSet, o.stand, o.tile, o.exclude = nil, nil, nil, landBlockSet()
                        end
                    end
                    Build.Phase = ("Produksi %s: block %d / %d"):format(PHASE_NAME[o.phase or "panen"] or "-", have, target)
                        .. (o.rowK and (" | baris y " .. P.rows[o.rowK]) or "")
                    local pr, nextReady, nReady = Build.produceStep(o)
                    if pr ~= "idle" then o.stuckAt = nil end
                    if pr == "idle" then
                        if not nextReady and (nReady or 0) == 0 and invCount(seed) <= 0 and have <= 0 then
                            Build.stop("Seed & block habis. Butuh " .. info.need .. " block")
                            break
                        end
                        if (nReady or 0) > 0 then
                            Build.Status = nReady .. " pohon siap belum terjangkau, dicoba lagi"
                            o.stuckAt = o.stuckAt or os.clock()
                            if os.clock() - o.stuckAt > 30 then -- reset daftar lewati & jalur
                                o.stuckAt = nil
                                table.clear(Build.FieldSkip)
                                table.clear(BadEdge)
                                Reach = nil
                            end
                        elseif nextReady then
                            Build.Status = "Menunggu pohon siap ±" .. waitText(nextReady)
                        elseif invCount(seed) <= 0 then
                            Build.Status = "Seed habis & tidak ada tempat pasang-pecah di samping karakter"
                        else
                            Build.Status = "Tidak ada tempat tanam, menunggu"
                        end
                        if not waitAuto(1000) then break end
                    end
                end
            end
        end
    end
    releaseInput()
end

---------------------------------------------------------------------
-- DIRT FARM "SESUAI GAMBAR": 2 tile kosong di ujung, baris selang-seling
---------------------------------------------------------------------
-- Naik / turun baris lewat lubang sementara: pecah 1 block, lewat, lalu pasang lagi.
function Build.here()
    local s = playerState()
    if not s or s.dead or not s.grounded then return nil end
    local x, y = startNode(s)
    return s, x, y
end

function Build.refill(x, y)
    local s = Build.here()
    if not s or fgIdAt(x, y) ~= 0 or not stateReaches(s, x, y, buildReach() - 0.08) then return false end
    local keep = Build.Reserve
    Build.Reserve = 0
    local ok = placeBuild({ x = x, y = y, idx = y * Refs.World.w + x }, s)
    Build.Reserve = keep
    if ok then waitAuto(State.PlaceMs) end
    return ok
end

function Build.open(x, y, live)
    for _ = 1, 40 do
        if not live() then return false end
        if fgIdAt(x, y) == 0 then return true end
        local r = Build.punch(x, y, false, live)
        if r == nil then return false end
    end
    return fgIdAt(x, y) == 0
end

function Build.climbOne(P, live)
    local s, sx, sy = Build.here()
    if not s then return false end
    local yr = sy - 1 -- baris tepat di atas kepala
    local list = {}
    for c = P.x0, P.x1 do
        for _, ax in ipairs({ c + 1, c - 1 }) do
            if ax >= P.x0 and ax <= P.x1 and Build.done(ax, yr) and openAt(ax, yr - 1) and openAt(c, yr - 1)
                and (fgIdAt(c, yr) == 0 or canBreak(fgIdAt(c, yr))) then
                list[#list + 1] = { c = c, ax = ax, cost = abs(c - sx) + (fgIdAt(c, yr) == 0 and 0 or 3) }
            end
        end
    end
    table.sort(list, function(a, b) return a.cost < b.cost end)
    local cancel = function() return not live() end
    for i = 1, math.min(4, #list) do
        local t = list[i]
        if not live() then return false end
        local _, cx = Build.here()
        if cx == t.c or walkTo(t.c, sy, 20, cancel) then
            Build.Status = ("Naik lewat lubang (%d,%d)"):format(t.c, yr)
            if Build.open(t.c, yr, live) then
                if walkTo(t.ax, yr - 1, 12, cancel) then
                    Build.refill(t.c, yr) -- tutup lagi lubangnya
                    return true
                end
                Build.refill(t.c, yr)
            end
        end
    end
    return false
end

function Build.descendOne(P, live)
    local s, sx, sy = Build.here()
    if not s then return false end
    local yr = sy + 1 -- lantai yang dipijak
    local list = {}
    for x = P.x0, P.x1 do
        if Build.done(x, yr) and canBreak(fgIdAt(x, yr)) and Build.done(x, yr + 2) then list[#list + 1] = x end
    end
    table.sort(list, function(a, b) return abs(a - sx) < abs(b - sx) end)
    local cancel = function() return not live() end
    for i = 1, math.min(4, #list) do
        local x = list[i]
        if not live() then return false end
        local _, cx = Build.here()
        if cx == x or walkTo(x, sy, 20, cancel) then
            Build.Status = ("Turun lewat lubang (%d,%d)"):format(x, yr)
            if Build.open(x, yr, live) then
                local untilAt = os.clock() + 2.5
                while live() and os.clock() < untilAt do
                    local _, _, ny = Build.here()
                    if ny and ny > sy then break end
                    task.wait(0.05)
                end
                Build.refill(x, yr)
                return true
            end
        end
    end
    return false
end

-- level k = berdiri di atas baris k
function Build.goLevel(P, k, live)
    local target, fails = P.rows[k] - 1, 0
    for _ = 1, 120 do
        if not live() then return false end
        local s, _, sy = Build.here()
        if not s then
            waitAuto(150)
        elseif sy == target then
            return true
        else
            local ok
            if sy > target then ok = Build.climbOne(P, live) else ok = Build.descendOne(P, live) end
            if not ok then
                if walkTo(P.cols[k][1], target, 12, function() return not live() end) then return true end
                fails += 1
                table.clear(BadEdge)
                if fails >= 3 then return false end
                waitAuto(500)
            end
        end
    end
    return false
end

function Build.missing(P, k)
    local y, list, now = P.rows[k], {}, os.clock()
    for _, x in ipairs(P.cols[k]) do
        local idx = y * P.W + x
        if not Build.done(x, y) and not skipped(Build.Skip, idx, now) then
            list[#list + 1] = { x = x, y = y, idx = idx }
        end
    end
    return list
end

function Build.lowestMissing(P)
    for k = P.K, 1, -1 do
        if #Build.missing(P, k) > 0 then return k end
    end
    return nil
end

-- Pasang baris k dari bawah (berdiri di baris k+1), sisakan 1 lubang untuk naik.
function Build.buildRow(P, k, live)
    if k >= P.K or not Build.goLevel(P, k + 1, live) then
        Build.placeStep(P) -- cara lama sebagai cadangan
        return
    end
    local y = P.rows[k]
    local missing = Build.missing(P, k)
    local hole = nil
    local _, sx = Build.here()
    if k > 1 and sx and invCount(Build.BlockId) - Build.Reserve >= #missing then
        local best
        for _, t in ipairs(missing) do
            if t.x + 1 <= P.x1 - Build.margin() or t.x - 1 >= P.x0 + Build.margin() then
                local d = abs(t.x - sx)
                if not best or d < best then best, hole = d, t.x end
            end
        end
    end
    local todo = {}
    for _, t in ipairs(missing) do
        if t.x ~= hole then todo[#todo + 1] = t end
    end
    local _, startX = Build.here()
    local pdir = (startX and startX > (P.x0 + P.x1) / 2) and -1 or 1
    while live() and #todo > 0 and invCount(Build.BlockId) > Build.Reserve do
        local s = Build.here()
        if not s then
            waitAuto(150)
        else
            table.sort(todo, function(a, b) return a.x * pdir < b.x * pdir end)
            local t = todo[1]
            if not stateReaches(s, t.x, t.y, buildReach() - 0.15) then
                -- maju beberapa tile sekaligus supaya 5 tile terjangkau dari satu tempat
                local ahead = math.clamp(t.x + pdir * math.max(0, math.floor(buildReach() - 2)), P.x0, P.x1)
                local stop = function() return not live() end
                local ok = walkTo(ahead, y + 1, 20, stop)
                local now = Build.here()
                if not ok or not now or not stateReaches(now, t.x, t.y, buildReach() - 0.15) then
                    ok = walkTo(t.x, y + 1, 20, stop) -- terlalu jauh: dekati tile-nya
                end
                local after = Build.here()
                if not ok or not after or not stateReaches(after, t.x, t.y, buildReach() - 0.15) then
                    skipTile(Build.Skip, t.idx, 20)
                    table.remove(todo, 1)
                end
            else
                local placed, i = 0, 1
                while i <= #todo and placed < Build.Burst and live() do
                    local u = todo[i]
                    local cur = Build.here()
                    if not cur or invCount(Build.BlockId) <= Build.Reserve then break end
                    if not stateReaches(cur, u.x, u.y, buildReach() - 0.15) then
                        i += 1
                    elseif fgIdAt(u.x, u.y) ~= 0 and not Build.open(u.x, u.y, live) then
                        skipTile(Build.Skip, u.idx, 1800)
                        table.remove(todo, i)
                    elseif placeBuild(u, cur) then
                        placed += 1
                        table.remove(todo, i)
                        task.wait(0.03)
                    else
                        skipTile(Build.Skip, u.idx, 20)
                        table.remove(todo, i)
                    end
                end
                if placed > 0 then waitAuto(State.PlaceMs) end
            end
        end
    end
    if live() and hole and #todo == 0 then
        if not Build.climbOne(P, live) then Build.refill(hole, y) end
    end
end

-- Tile tanam kosong & pohon di atas 1 baris
function Build.levelInfo(P, k, seed)
    local y, set, free, ready, growing, nextAt = P.rows[k] - 1, {}, 0, 0, 0, nil
    local st = workspace:GetServerTimeNow()
    for _, x in ipairs(P.cols[k]) do
        if Build.done(x, y + 1) then
            local id = fgIdAt(x, y)
            if id == 0 then
                if seed and plantSpotOk(x, y, seed) then
                    set[y * P.W + x] = true
                    free += 1
                end
            elseif id == seed then
                local at = treeReadyAt(x, y, id)
                if at and st >= at then
                    ready += 1
                elseif at then
                    growing += 1
                    if not nextAt or at - st < nextAt then nextAt = at - st end
                end
            end
        end
    end
    return { set = set, free = free, ready = ready, growing = growing, nextAt = nextAt }
end

function Build.scanLevels(P, seed)
    local all = { ready = 0, growing = 0, free = 0, nextAt = nil, readyK = nil, freeK = nil }
    local _, _, sy = Build.here()
    local readyD, freeD
    for k = 1, P.K do
        local v = Build.levelInfo(P, k, seed)
        local d = abs((sy or 0) - (P.rows[k] - 1))
        local blocked = (Build.LevelSkip[k] or 0) > os.clock()
        all.ready += v.ready
        all.growing += v.growing
        all.free += v.free
        if v.nextAt and (not all.nextAt or v.nextAt < all.nextAt) then all.nextAt = v.nextAt end
        if not blocked and v.ready > 0 and (not readyD or d < readyD) then readyD, all.readyK = d, k end
        if not blocked and v.free > 0 and (not freeD or d < freeD) then freeD, all.freeK = d, k end
    end
    return all
end

function Build.pickLevel(P, k, live, ids)
    if not Drops.list then return end
    local y = P.rows[k] - 1
    if Build.Teleport and Build.VacSkip then Build.vacuum(P, live, y); return end
    Move.fetchDrops(live, 999, function(d)
        return math.floor(d.y) == y and d.x >= P.x0 and d.x < P.x1 + 1 and (not ids or ids[d.id] == true)
            and not Build.nearSpot(d)
    end, 20)
end

function Build.workLevel(P, k, o, harvest, live)
    if not Build.goLevel(P, k, live) then
        Build.LevelSkip[k] = os.clock() + 30
        Build.Status = ("Baris y %d belum terjangkau, dicoba lagi nanti"):format(P.rows[k])
        return
    end
    local before = Build.levelInfo(P, k, o.seed)
    o.plantSet = before.set
    table.clear(Build.Row)
    local y = P.rows[k] - 1
    for _ = 1, 250 do
        if not live() then return end
        FC = Build.cfg(o, harvest, not harvest)
        FC.area = function(x, ty) return ty == y and x >= P.x0 and x <= P.x1 end
        if fieldStep() == "idle" then break end
        task.wait()
    end
    if harvest then Build.pickLevel(P, k, live) end
    local after = Build.levelInfo(P, k, o.seed)
    if after.ready == before.ready and after.free == before.free then
        Build.LevelSkip[k] = os.clock() + 30
    elseif not harvest then
        Build.Marks[k] = true
    end
end

-- Menunggu: ambil block / seed yang dijatuhkan di area farm
function Build.watchDrops(P, live, ids)
    for _, d in ipairs(Drops.snapshot()) do
        if ids[d.id] and not Build.nearSpot(d) and d.x >= P.x0 - 2 and d.x < P.x1 + 3 then
            local dy = math.floor(d.y)
            for k = 1, P.K do
                if P.rows[k] - 1 == dy then
                    if Build.goLevel(P, k, live) then
                        Move.fetchDrops(live, 999, function(v)
                            return ids[v.id] == true and math.floor(v.y) == dy and not Build.nearSpot(v)
                        end, 20)
                    end
                    return
                end
            end
        end
    end
end

function Build.pictureLoop(runId)
    local function live() return Build.Running and alive() and Build.RunId == runId end
    local seed = seedOfBlock(Build.BlockId)
    local o = { seed = seed, block = Build.BlockId, live = live }
    local ids = { [Build.BlockId] = true }
    if seed then ids[seed] = true end
    local harvesting, swept = false, false
    Build.LevelSkip, Build.Marks = {}, {}
    do
        local s, P = playerState(), Build.plan()
        Build.FirstDir = (s and P and s.x > (P.x0 + P.x1) / 2) and -1 or 1
    end
    while live() do
        task.wait()
        local P = Build.plan()
        if not P then
            Build.stop("Tidak ada baris Dirt Farm di world ini")
            break
        end
        Build.ActivePlan = P
        if Build.lavaStep(P, live) then continue end
        if Build.autoDrop(P, live, o) then continue end
        if Build.Surface == nil then Build.Surface = Build.findSurface(P) end
        local carve = Build.carveList(P)
        local info = landInfo(Build.BlockId, P, carve)
        Build.Info, Build.InfoAt = info, os.clock()

        -- 1) PECAH dari atas ke bawah
        if #carve > 0 then
            Build.Reserve = 0
            Build.Phase = ("Pecah: sisa %d tile"):format(#carve)
            local r = Build.carveStep(P, carve, live)
            if r ~= "none" then continue end
        elseif not swept then
            swept = true
            Build.Phase = "Ambil block hasil pecahan"
            Build.sweep(P, live, ids, 60)
            continue
        end

        local have = invCount(Build.BlockId)
        local seeds = seed and invCount(seed) or 0
        local trees = Build.scanLevels(P, seed)
        local k = Build.lowestMissing(P)
        -- sisakan block hanya kalau tidak punya seed & pohon sama sekali
        Build.Reserve = (Build.FindSeed and seed and k and seeds == 0 and trees.ready + trees.growing == 0
            and info.need > have) and Build.RESERVE or 0

        if not k and info.need > 0 and (o.retry or 0) < 2 then -- ada yang sempat dilewati: coba lagi
            o.retry = (o.retry or 0) + 1
            table.clear(Build.Skip)
            table.clear(BadEdge)
            Reach = nil
            if not waitAuto(1500) then break end
            continue
        end
        if not k and trees.ready + trees.growing == 0 then
            Build.Phase = "Bersihkan drop terakhir"
            Build.sweep(P, live, nil, 90)
            if not live() then break end
            Build.stop("Dirt Farm selesai (" .. info.done .. " block"
                .. (info.need > 0 and (", " .. info.need .. " tile tidak terjangkau") or "") .. ")")
            if Build.ThenPabrik then
                if not Pabrik.SeedId then Pabrik.SeedId = seed end
                Pabrik.start()
            end
            break
        end

        -- 2) PANEN kalau block habis dan ada pohon siap (selesaikan semua dulu)
        if trees.ready == 0 then harvesting = false end
        if trees.readyK and (harvesting or have <= Build.Reserve or not k) then
            harvesting = true
            Build.Phase = ("Panen: %d pohon siap"):format(trees.ready)
            Build.workLevel(P, trees.readyK, o, true, live)
        elseif k and have > Build.Reserve then
            -- 3) PASANG ke atas
            Build.Phase = ("Pasang ke atas: sisa %d tile, punya %d"):format(info.need, have)
            Build.buildRow(P, k, live)
            if not waitAuto(100) then break end
        elseif seeds > 0 and trees.freeK then
            -- 4) TANAM
            Build.Phase = ("Tanam seed: punya %d"):format(seeds)
            Build.workLevel(P, trees.freeK, o, false, live)
        elseif trees.growing > 0 then
            Build.Phase = ("Menunggu %d pohon tumbuh"):format(trees.growing)
                .. (trees.nextAt and (" (" .. waitText(trees.nextAt) .. ")") or "")
            Build.watchDrops(P, live, ids)
            if not waitAuto(1000) then break end
        elseif Build.FindSeed and seed and have > 0 and seeds == 0 and trees.free > 0 then
            -- pasang-pecah sisa block untuk mencari seed
            Build.Phase = "Cari seed dari sisa block"
            Build.Reserve = 0
            if not Build.bootstrap(o) and not waitAuto(1500) then break end
        else
            Build.Phase = "Menunggu dirt / seed"
            Build.Status = "Jatuhkan / berikan dirt atau seed di area farm"
            Build.watchDrops(P, live, ids)
            if not waitAuto(1500) then break end
        end
    end
    releaseInput()
end

---------------------------------------------------------------------
-- DIRT FARM PINTAR: teleport, panen otomatis, scan realtime
-- Naik / turun baris TIDAK memecah block lagi.
---------------------------------------------------------------------
Build.Teleport = true -- false = jalan kaki seperti biasa
Build.TpWait = 0.2    -- jeda setelah teleport (naikkan kalau sering ketarik balik)
Build.GrowSec = 32    -- dipakai kalau waktu pohon tidak terbaca dari game

function Build.standable(x, y)
    local w = Refs.World
    return w ~= nil and x >= 0 and x < w.w and y >= 0 and y < w.h - 1 and openAt(x, y) and realSupport(x, y)
end

-- Tempat berdiri terdekat yang menjangkau tile (tx,ty)
function Build.spotFor(tx, ty, R, placing, maxY)
    local s = playerState()
    if not s then return nil end
    local best, bd = nil, nil
    local n = math.max(1, math.floor(R))
    for cy = ty - n, ty + n do
        for cx = tx - n, tx + n do
            local fake = { x = cx + 0.5, y = cy + 1 }
            if (not maxY or cy <= maxY) and Build.standable(cx, cy) and stateReaches(fake, tx, ty, R)
                and not (placing and overlapsPlayer(tx, ty, fake)) then
                local d = abs(cx + 0.5 - s.x) + abs(cy + 1 - s.y) * 8 -- utamakan baris sekarang
                if not bd or d < bd then best, bd = { x = cx, y = cy }, d end
            end
        end
    end
    return best
end

-- Jalan LANGSUNG ke tile di baris yang sama: tombol arah ditahan sampai tujuan,
-- tidak berhenti di tiap koordinat. Lantai yang bolong / terhalang: pakai A* biasa.
function Build.go(tx, ty, live)
    local s = playerState()
    if not s or s.dead then return false end
    local sx, sy = floor(s.x), floor(s.y - 0.475)
    local clear = s.grounded and sy == ty
    if clear then
        for x = math.min(sx, tx), math.max(sx, tx) do
            if not openAt(x, ty) or (x ~= sx and not realSupport(x, ty)) then clear = false; break end
        end
    end
    if clear then
        Build.Status = ("Menuju (%d,%d)"):format(tx, ty)
        local cx, t0 = tx + 0.5, os.clock()
        local limit = 2 + abs(cx - s.x) * 0.4
        AutoInput.active = true
        while live() and os.clock() - t0 < limit do
            local p = playerState()
            if not p or p.dead then break end
            if p.grounded and floor(p.y - 0.475) ~= ty then break end
            if p.grounded and floor(p.x) == tx and abs(p.x - cx) <= 0.3 then
                releaseInput()
                return true
            end
            steerX(p, cx, 0.15)
            if not frame() then break end
        end
        releaseInput()
    end
    if not live() then return false end
    return walkTo(tx, ty, 30, function() return not live() end)
end

-- NAIK / TURUN DENGAN LOMPAT (meniru rekaman manual): keluar dari ujung baris ke lorong kosong,
-- lompat di udara sampai sedikit di atas block tujuan, lalu tekan ke arah baris -> mendarat di atasnya.
-- Murni tombol gerak: tidak menulis posisi dan tidak tembus block. Meleset = lompat lagi di udara.
--   edge = sisi block baris (x), dir = arah dari lorong ke baris, feet = tinggi kaki di tujuan
function Build.airClimb(live, edge, dir, sy, ny)
    local feet = ny + 1
    local hover = edge - dir * 0.45 -- badan (lebar 0.6) tetap di luar block, tapi dekat
    local t0, last = os.clock(), os.clock()
    local jumping, rose, pressAt, releasedAt, fails = false, false, 0, 0, 0
    releaseInput()
    AutoInput.active = true
    while live() and os.clock() - t0 < 8 do
        local p = playerState()
        if not p or p.dead then break end
        local now = os.clock()
        local dt = math.clamp(now - last, 1 / 60, 0.1)
        last = now
        local vy = p.vy or 0 -- negatif = naik
        if p.grounded then
            local row = floor(p.y - 0.475)
            if row == ny and (p.x - edge) * dir > -0.3 then
                releaseInput()
                return true
            end
            if row ~= ny and row ~= sy then break end -- jatuh ke tempat lain
        end
        -- tekan ke arah baris hanya saat kaki di sekitar tinggi tujuan (tidak balik ke baris asal)
        local near = p.y <= feet + 0.6 and p.y >= feet - 1.65
        steerX(p, near and (edge + dir * 0.55) or hover, 0.1)
        if jumping then
            if vy < -1 then rose = true end
            -- lepas tepat sebelum terlalu tinggi, supaya jatuhnya pelan dan pas di block
            if (rose and (p.y + math.min(vy, 0) * dt <= feet - 0.3 or vy >= -0.5))
                or now - pressAt > (rose and 0.6 or 0.25) then
                AutoInput.jump, jumping, releasedAt = false, false, now
                fails = rose and 0 or fails + 1
                if fails >= 4 then
                    Build.Status = "Lompat udara tidak jalan di world ini"
                    break
                end
            end
        elseif vy >= 0 and p.y >= feet + 0.5 and now - releasedAt > 0.05
            and (p.x - edge) * dir <= -0.29 then
            AutoInput.jump, jumping, rose, pressAt = true, true, false, now
        end
        task.wait()
    end
    releaseInput()
    return false
end

-- Nyalakan lompat udara hanya selama airClimb
function Build.jumpTo(c, sy, ny, live)
    local w = Refs.World
    if not w then return false end
    Build.AirJump = true
    hookJammer()
    if rawget(w, "jammerOn") ~= infJumpWrapper then
        Build.AirJump = false
        Build.Status = "Lompat udara tidak bisa diaktifkan (jammerOn tidak ada)"
        return false
    end
    w.ghost = false -- harus menabrak block seperti main biasa
    local edge = c.dir > 0 and c.inx or c.inx + 1
    local ran, ok = pcall(Build.airClimb, live, edge, c.dir, sy, ny)
    Build.AirJump = false
    if not Misc.InfJump then unhookJammer() end
    w.ghost = Misc.Ghost == true
    releaseInput()
    if not ran then error(ok, 0) end
    return ok
end

-- Jatuh ke dasar lorong ujung (di bawah / di antara baris): lompat balik ke baris terdekat di atasnya
function Build.recover(P, live)
    local m = Build.margin()
    local s = playerState()
    if not P or m < 1 or not s or s.dead or not s.grounded then return false end
    local sx, sy = floor(s.x), floor(s.y - 0.475)
    local c
    if sx < P.x0 + m then
        c = { sx = P.x0 + m - 1, inx = P.x0 + m, dir = 1 }
    elseif sx > P.x1 - m then
        c = { sx = P.x1 - m + 1, inx = P.x1 - m, dir = -1 }
    else
        return false -- di dalam lahan: jalan biasa (A*) sudah bisa
    end
    local top = P.rows[1] - 1
    local offRow = (sy - top) % 2 ~= 0
    local under = sy > P.rows[P.K] - 1 and not openAt(c.inx, sy)
    if not offRow and not under then return false end
    for ny = sy - 1, math.max(0, sy - 20), -1 do
        if not openAt(c.sx, ny) then return false end
        if (ny - top) % 2 == 0 and openAt(c.inx, ny) then
            Build.Status = ("Jatuh, lompat balik ke y %d"):format(ny + 1)
            if not (solidAt(c.inx, ny + 1) or platformAt(c.inx, ny + 1)) then
                if not placeBuild({ x = c.inx, y = ny + 1, idx = (ny + 1) * P.W + c.inx }, s) then return false end
                if not waitAuto(math.max(State.PlaceMs, 300)) then return false end
            end
            return Build.jumpTo(c, sy, ny, live)
        end
    end
    return false
end

-- Pindah TEPAT 1 baris (2 tile) lewat ujung lahan dengan lompat. true = sudah berdiri di baris tujuan
function Build.stepRow(P, up, tx, live)
    local m = Build.margin()
    local w = Refs.World
    local s = playerState()
    if not w or m < 1 or not s or s.dead or not s.grounded then return false end
    local sy = floor(s.y - 0.475)
    local ny = up and sy - 2 or sy + 2
    if ny < 0 then return false end
    local best
    for _, c in ipairs({ { sx = P.x0 + m - 1, inx = P.x0 + m, dir = 1 }, { sx = P.x1 - m + 1, inx = P.x1 - m, dir = -1 } }) do
        if openAt(c.sx, sy) and openAt(c.sx, ny) and openAt(c.sx, up and sy - 1 or sy + 1) and openAt(c.inx, ny) then
            c.cost = abs(s.x - c.sx - 0.5) -- ujung yang paling dekat
            if not best or c.cost < best.cost then best = c end
        end
    end
    local c = best
    if not c then
        Build.Status = "Tidak ada lorong kosong di ujung baris untuk naik"
        return false
    end

    -- pijakan di ujung baris tujuan masih bolong: pasang dulu
    if not (solidAt(c.inx, ny + 1) or platformAt(c.inx, ny + 1)) then
        if not up or not Build.go(c.inx, sy, live) then return false end
        s = playerState()
        if not s or not placeBuild({ x = c.inx, y = ny + 1, idx = (ny + 1) * P.W + c.inx }, s) then return false end
        if not waitAuto(math.max(State.PlaceMs, 300)) then return false end
    end
    if not Build.go(c.inx, sy, live) then return false end
    releaseInput()
    if not waitAuto(120) then return false end

    Build.Status = (up and "Lompat naik ke y %d" or "Turun ke y %d"):format(ny + 1)
    if not Build.jumpTo(c, sy, ny, live) then return false end

    -- berdiri dulu: kalau server menolak, karakter akan ditarik balik di sini
    if not waitAuto(Build.SettleMs or 300) then return false end
    s = playerState()
    if s and s.grounded and floor(s.y - 0.475) == ny then
        return Build.go(c.inx, ny, live)
    end
    Build.SettleMs = math.min(1500, (Build.SettleMs or 300) + 250)
    notify("Naik ditarik balik", ("posisi y %.2f, tujuan %d"):format(s and s.y or -1, ny + 1), 4)
    return false
end

-- REKAM GERAKAN: catat posisi, kecepatan & tombol tiap frame saat kamu main MANUAL.
-- Hasilnya disalin ke clipboard dan disimpan ke file xoercy_rekaman.txt
function Build.record(on)
    if not on then
        local r = Build.Rec
        if not r then return end
        Build.Rec = nil
        r.conn:Disconnect()
        local text = table.concat(r.lines, "\n")
        local copied, saved = false, false
        local clip = setclipboard or toclipboard
        if type(clip) == "function" then copied = pcall(clip, text) end
        if type(writefile) == "function" then saved = pcall(writefile, "xoercy_rekaman.txt", text) end
        notify("Rekaman selesai", ("%d baris | %s | %s"):format(#r.lines,
            copied and "SUDAH DISALIN, tinggal tempel" or "clipboard tidak bisa",
            saved and "file xoercy_rekaman.txt" or "file tidak tersimpan"), 8)
        return
    end
    if Build.Rec then return end
    local w, s = Refs.World, playerState()
    if not w or not s then notify("Rekam", "Masuk world dulu / tekan 'Hubungkan ke game'", 5); return end
    if Build.Running then Build.stop("Dihentikan: merekam gerakan") end
    local hooked = OrigIsDown ~= nil or AutoInput.bindMenu()
    AutoInput.active, AutoInput.Raw = false, {}

    local lines = { "XOERCY REKAM v1", ("world=%dx%d speedScale=%s tombol=%s"):format(w.w, w.h,
        tostring(w.speedScale or 1), hooked and "terbaca" or "TIDAK terbaca") }
    local fields = {}
    for k, v in pairs(s) do
        local t = type(v)
        if t == "number" or t == "boolean" or t == "string" then fields[#fields + 1] = tostring(k) .. "=" .. tostring(v) end
    end
    table.sort(fields)
    lines[#lines + 1] = "state: " .. table.concat(fields, " ")
    -- peta sekitar karakter: # padat, . kosong, P karakter
    local px, py = floor(s.x), floor(s.y - 0.475)
    lines[#lines + 1] = ("peta x=%d..%d y=%d..%d"):format(px - 10, px + 10, py - 10, py + 3)
    for y = py - 10, py + 3 do
        local row = {}
        for x = px - 10, px + 10 do
            row[#row + 1] = (x == px and y == py) and "P" or (solidAt(x, y) and "#" or ".")
        end
        lines[#lines + 1] = table.concat(row)
    end
    lines[#lines + 1] = "t_ms,x,y,vx,vy,tanah,kiri,kanan,lompat"

    local t0, prev = os.clock(), ""
    local r = { lines = lines }
    Build.Rec = r
    r.conn = RunService.Heartbeat:Connect(function()
        if Build.Rec ~= r then return end
        local p = playerState()
        if p then
            local raw = AutoInput.Raw
            local data = ("%.3f,%.3f,%.2f,%.2f,%d,%d,%d,%d"):format(p.x, p.y, p.vx or 0, p.vy or 0,
                p.grounded and 1 or 0, raw.left and 1 or 0, raw.right and 1 or 0, raw.jump and 1 or 0)
            if data ~= prev then -- diam tidak dicatat berulang
                prev = data
                lines[#lines + 1] = math.floor((os.clock() - t0) * 1000) .. "," .. data
            end
        end
        if os.clock() - t0 > 40 or #lines > 1500 or not alive() then
            Build.record(false)
            if UI.RecordToggle then pcall(function() UI.RecordToggle:Set(false) end) end
        end
    end)
    table.insert(Connections, r.conn)
    notify("Rekam mulai", "Naik MANUAL 3-4 baris sekarang (maks 40 detik)", 6)
end

-- Naik / turun sampai baris ty, satu baris demi satu baris
function Build.lift(P, tx, ty, live)
    local fails = 0
    for _ = 1, 80 do
        if not live() then return false end
        local s = playerState()
        if not s or s.dead then return false end
        if not s.grounded then
            task.wait(0.05)
        else
            local sy = floor(s.y - 0.475)
            if sy == ty then return true end
            if (sy - ty) % 2 ~= 0 then return false end -- bukan lorong baris
            if Build.stepRow(P, sy > ty, tx, live) then
                fails = 0
            else
                fails += 1
                if fails >= 4 then
                    Build.Status = (("Gagal pindah baris ke y %d"):format(ty + 1))
                    return false
                end
                waitAuto(300)
            end
        end
    end
    return false
end

-- Scan sekitar karakter: tile lahan kosong yang terjangkau langsung dipasang
function Build.fixNearby(P, live)
    if not P then return end
    for k = P.K, 1, -1 do
        for _, t in ipairs(Build.missing(P, k)) do
            if not live() or invCount(Build.BlockId) <= (Build.Reserve or 0) then return end
            local s = playerState()
            if not s or s.dead or not s.grounded then return end
            if fgIdAt(t.x, t.y) == 0 and stateReaches(s, t.x, t.y, buildReach() - 0.15)
                and not overlapsPlayer(t.x, t.y, s) and placeBuild(t, s) then
                skipTile(Build.Skip, t.idx, 1.5)
                if not waitAuto(State.PlaceMs) then return end
            end
        end
    end
end

-- Pindah ke tile: beda baris naik / turun 1 baris lewat ujung, satu baris cukup jalan kaki.
function Build.walkRows(tx, ty, live)
    local s = playerState()
    if not s or s.dead then return false end
    if s.grounded and floor(s.x) == tx and floor(s.y - 0.475) == ty then return true end
    local P = Build.ActivePlan
    if Land.Picture and P and floor(s.y - 0.475) ~= ty and Build.recover(P, live) then
        s = playerState()
        if not s then return false end
    end
    local sy = floor(s.y - 0.475)
    if Land.Picture and P and sy ~= ty and (sy - ty) % 2 == 0 then
        -- gagal naik: JANGAN dipaksa cari jalan lain (itu yang bikin turun lalu memutar)
        if not Build.lift(P, tx, ty, live) then return false end
    end
    return Build.go(tx, ty, live)
end

function Build.tp(tx, ty, live)
    if Build.walkRows(tx, ty, live) then return true end
    -- gagal naik / pindah: respawn ke pintu putih, lalu turun ke tujuan dari atas (A*, tanpa lompat udara)
    Build.RespawnTried = Build.RespawnTried or {}
    local key = tx .. "," .. ty
    if not Land.Picture or not live() or Build.RespawnTried[key] or os.clock() < (Build.RespawnAt or 0) then return false end
    -- maksimal 2x respawn darurat per 3 menit
    if os.clock() - (Build.RespawnWindow or 0) > 180 then Build.RespawnWindow, Build.RespawnCount = os.clock(), 0 end
    if Build.RespawnCount >= 2 then return false end
    Build.RespawnCount += 1
    Build.RespawnTried[key] = true
    Build.RespawnAt = os.clock() + 12
    notify("Dirt Farm", ("Tidak bisa ke (%d,%d), respawn dulu"):format(tx, ty), 4)
    if not Build.respawn(live, "Respawn, lalu turun dari atas") or not live() then return false end
    local ok = walkTo(tx, ty, 45, function() return not live() end)
    if not ok and live() then notify("Dirt Farm", ("Dari pintu juga tidak ada jalan ke (%d,%d)"):format(tx, ty), 6) end
    return ok
end

function Build.move(tx, ty, live) return Build.tp(tx, ty, live) end

-- Berada di posisi yang menjangkau tile
function Build.reach(x, y, R, placing, live)
    local s = playerState()
    if s and s.grounded and stateReaches(s, x, y, R) and not (placing and overlapsPlayer(x, y, s)) then return true end
    local spot = Build.spotFor(x, y, R, placing)
    if not spot or not Build.move(spot.x, spot.y, live) then return false end
    s = playerState()
    return s ~= nil and s.grounded and stateReaches(s, x, y, R) and not (placing and overlapsPlayer(x, y, s))
end

-- Drop ini masih perlu diambil? (di dalam lahan, tas belum penuh, tidak terkubur)
function Build.wantDrop(P, d, onlyY)
    local x, y = floor(d.x), floor(d.y)
    local w = Refs.World
    if not w or x < 0 or y < 0 or x >= w.w or y >= w.h then return false end -- seluruh world
    if Build.stashed(x, y) then return false end
    if Build.Clearing and Build.ClearMaxY and y > Build.ClearMaxY then return false end
    if d.armed == false and d.id ~= 112 then return false end
    if onlyY and y ~= onlyY then return false end
    if not d.uid or d.display or (d.n or 0) <= 0 or solidAt(x, y) or Build.nearSpot(d) then return false end
    if d.id ~= 112 and (invCount(d.id) >= 200 or Drops.room(d.id) == 0) then return false end -- tas penuh: biarkan dulu
    if (Build.FullUntil[d.id] or 0) > os.clock() then return false end
    if ((Build.Unreach or {})[d.uid] or 0) > os.clock() then return false end
    return (Build.VacSkip[d.uid] or 0) < os.clock()
end

function Build.pendingDrops(P, onlyY)
    local out = {}
    for _, d in ipairs(Drops.snapshot()) do
        if Build.wantDrop(P, d, onlyY) then out[#out + 1] = d end
    end
    return out
end

-- Ambil drop 1 BARIS sekali jalan: mulai dari ujung terdekat, terus satu arah sampai ujung lain.
-- Baris yang paling dekat dikerjakan dulu. true = masih ada yang dikerjakan
function Build.vacuum(P, live, onlyY)
    local list = Build.pendingDrops(P, onlyY)
    local s = playerState()
    if not s or #list == 0 then return false end
    local row, bd = nil, nil
    for _, d in ipairs(list) do
        local dist = abs(floor(d.y) + 1 - s.y) * 1000 + abs(d.x - s.x)
        if not bd or dist < bd then row, bd = floor(d.y), dist end
    end
    local inRow = {}
    for _, d in ipairs(list) do
        if floor(d.y) == row then inRow[#inRow + 1] = d end
    end
    table.sort(inRow, function(a, b) return a.x < b.x end)
    if abs(inRow[#inRow].x - s.x) < abs(inRow[1].x - s.x) then
        for i = 1, #inRow // 2 do inRow[i], inRow[#inRow + 1 - i] = inRow[#inRow + 1 - i], inRow[i] end
    end
    for _, d in ipairs(inRow) do
        if not live() then break end
        if Drops.key(Drops.list, d) ~= nil and Build.wantDrop(P, d, row) then
            local x, y = floor(d.x), floor(d.y)
            Build.Status = ("Ambil drop (%d,%d)"):format(x, y)
            local before = invCount(d.id)
            local spot = Build.standable(x, y) and { x = x, y = y } or Build.spotFor(x, y, 1.2, false)
            if spot and Build.walkRows(spot.x, spot.y, live) then
                task.wait(0.12)
                if Drops.key(Drops.list, d) ~= nil then Move.visitDrop(d, function() return not live() end) end
            end
            if Drops.key(Drops.list, d) ~= nil and (d.n or 0) > 0 then
                -- belum terambil: coba lagi sebentar, setelah 3x gagal ditunda lama
                Build.DropTries = Build.DropTries or {}
                local tries = (Build.DropTries[d.uid] or 0) + 1
                Build.DropTries[d.uid] = tries
                Build.VacSkip[d.uid] = os.clock() + 1
                if tries >= 3 then
                    -- 3x gagal: ingat 5 menit supaya tidak didatangi berulang-ulang
                    Build.Unreach = Build.Unreach or {}
                    Build.Unreach[d.uid], Build.DropTries[d.uid] = os.clock() + 300, 0
                end
                if d.id ~= 112 and invCount(d.id) <= before then
                    -- 2x didatangi tapi tas tidak bertambah: anggap penuh, biarkan 60 detik
                    Build.Miss[d.id] = (Build.Miss[d.id] or 0) + 1
                    if Build.Miss[d.id] >= 2 then
                        Build.Miss[d.id], Build.FullUntil[d.id] = 0, os.clock() + 60
                    end
                end
            else
                Build.Miss[d.id] = 0
            end
        end
    end
    return true
end

-- Waktu pohon matang. Dirt matang 32 detik: kalau data game tidak terbaca / meleset,
-- pakai hitungan sejak pohon pertama kali terlihat.
function Build.readyAt(x, y, seed, idx, st)
    Build.Seen[idx] = Build.Seen[idx] or st
    local it = ItemDB[seed]
    local grow = it and tonumber(it.grow)
    local at = treeReadyAt(x, y, seed)
    if not at then return Build.Seen[idx] + ((grow and grow > 0) and grow or Build.GrowSec) end
    if not (grow and grow > 0) then at += Build.GrowSec end
    local block = ItemDB[Build.BlockId]
    if block and string.lower(tostring(block.name or "")) == "dirt" then
        at = math.min(at, Build.Seen[idx] + Build.GrowSec)
    end
    return at
end

-- Pohon di lahan: daftar siap panen, jumlah masih tumbuh, detik tercepat
function Build.treeScan(P, seed)
    local ready, growing, nextIn = {}, 0, nil
    if not seed then return ready, growing, nextIn end
    local st = workspace:GetServerTimeNow()
    for k = 1, P.K do
        local y = P.rows[k] - 1
        for x = P.x0, P.x1 do
            local idx = y * P.W + x
            if y >= 0 and fgIdAt(x, y) == seed then
                local at = Build.readyAt(x, y, seed, idx, st)
                if st < at + 0.3 then
                    growing += 1
                    if not nextIn or at - st < nextIn then nextIn = at - st end
                elseif not skipped(Build.FieldSkip, idx) then
                    ready[#ready + 1] = { x = x, y = y, idx = idx }
                end
            else
                Build.Seen[idx] = nil
            end
        end
    end
    return ready, growing, nextIn
end

-- Urutkan tile seperti ular: selesaikan 1 baris (y) dulu, arah baris itu TETAP
-- sampai barisnya habis (tidak balik arah di tengah jalan).
function Build.sweepOrder(list, key)
    local s = playerState()
    if not s or #list == 0 then return list end
    local cur = Build.Lane[key]
    local found = false
    for _, t in ipairs(list) do
        if cur and t.y == cur.y then found = true; break end
    end
    if not found then
        local y, bd = nil, nil
        for _, t in ipairs(list) do
            local d = abs(t.y + 1 - s.y)
            if not bd or d < bd then y, bd = t.y, d end
        end
        local lo, hi = math.huge, -math.huge
        for _, t in ipairs(list) do
            if t.y == y then lo, hi = math.min(lo, t.x), math.max(hi, t.x) end
        end
        cur = { y = y, dir = (abs(hi + 0.5 - s.x) < abs(lo + 0.5 - s.x)) and -1 or 1 }
        Build.Lane[key] = cur
    end
    local row = {}
    for _, t in ipairs(list) do
        if t.y == cur.y then row[#row + 1] = t end
    end
    table.sort(row, function(a, b) return a.x * cur.dir < b.x * cur.dir end)
    return row
end

-- Kerjakan tile 1 baris SAMBIL JALAN satu arah: tidak perlu pas di tengah tile.
-- list sudah urut sesuai arah. act(t) dijalankan begitu tile masuk jangkauan.
-- stop = true: berhenti dulu saat mengerjakan (memukul). fail(t) = tile tidak terjangkau.
function Build.glide(list, R, placing, stop, live, act, fail)
    local i, lastX, movedAt = 1, nil, os.clock()
    local tries, tryAt = 0, 0
    while i <= #list and live() do
        local t = list[i]
        local s = playerState()
        if not s or s.dead then break end
        if s.grounded and stateReaches(s, t.x, t.y, R) and not (placing and overlapsPlayer(t.x, t.y, s)) then
            if stop then releaseInput() end
            if act(t) == false then break end
            i += 1
            movedAt = os.clock()
        else
            local dx = t.x + 0.5 - s.x
            local dir = dx > 0 and 1 or -1
            if not lastX or abs(s.x - lastX) > 0.08 then lastX, movedAt = s.x, os.clock() end
            local canWalk = abs(dx) > R - 0.5 and abs(dx) < 12 and abs(t.y + 0.5 - (s.y - 0.475)) <= 1.5
                and os.clock() - movedAt < 0.6
                and (not s.grounded or Build.standable(floor(s.x + dir * 0.7), floor(s.y - 0.475)))
            if canWalk then
                AutoInput.active = true
                AutoInput.left, AutoInput.right = dir < 0, dir > 0
                if not frame() then break end
            else
                -- beda baris / ada celah / mentok: baru pindah posisi
                releaseInput()
                if tryAt ~= i then tries, tryAt = 0, i end
                tries += 1
                -- maks 3x pindah untuk 1 tile, setelah itu dilewati
                if tries > 3 or not Build.reach(t.x, t.y, R, placing, live) then
                    fail(t)
                    i += 1
                end
                lastX, movedAt = nil, os.clock()
                if not frame() then break end -- WAJIB jeda: tanpa ini game bisa beku
            end
        end
    end
    releaseInput()
end

-- Panen SEMUA pohon siap di 1 baris, lalu ambil hasilnya sebelum pindah baris
function Build.harvest(list, seed, live, P)
    local row = Build.sweepOrder(list, "panen")
    if #row == 0 then return false end
    local function fail(t)
        -- gagal 3x (dikunci dll): tunda lama supaya tidak didatangi terus
        local tries = (Build.VacTry[-t.idx] or 0) + 1
        Build.VacTry[-t.idx] = tries
        skipTile(Build.FieldSkip, t.idx, tries >= 3 and 30 or 1)
    end
    Build.glide(row, punchReach() - 0.15, false, true, live, function(t)
        if fgIdAt(t.x, t.y) ~= seed then return true end
        for _ = 1, 30 do
            Build.Status = ("Panen (%d,%d)"):format(t.x, t.y)
            local r = Build.punch(t.x, t.y, false, live)
            if r == nil then break end
            if r == "broke" or fgIdAt(t.x, t.y) ~= seed then
                Build.Harvested += 1
                return true
            end
        end
        fail(t)
        return true
    end, fail)
    if live() then
        Drops.waitSpawn(row)
        Build.vacuum(P, live, row[1].y)
    end
    return true
end

-- Tanam paling banyak "quota" pohon saja (sesuai kebutuhan block)
function Build.plantStep(P, seed, live, quota)
    local free = {}
    for k = 1, P.K do
        local y = P.rows[k] - 1
        for _, x in ipairs(P.cols[k]) do
            local idx = y * P.W + x
            if Build.done(x, y + 1) and not skipped(Build.FieldSkip, idx) and plantSpotOk(x, y, seed) then
                free[#free + 1] = { x = x, y = y, idx = idx }
            end
        end
    end
    quota = math.min(quota, invCount(seed))
    if not playerState() or #free == 0 or quota <= 0 then return false end
    -- tanam di tempat karakter berada: baris terdekat, tile terdekat (tidak mengunci baris lama)
    local s = playerState()
    local feet = floor(s.y - 0.475)
    local row, bd = nil, nil
    for _, t in ipairs(free) do
        local d = abs(t.y - feet) * 1000 + abs(t.x + 0.5 - s.x)
        if not bd or d < bd then row, bd = t.y, d end
    end
    local near = {}
    for _, t in ipairs(free) do
        if t.y == row then near[#near + 1] = t end
    end
    table.sort(near, function(a, b) return a.x < b.x end)
    if abs(near[#near].x + 0.5 - s.x) < abs(near[1].x + 0.5 - s.x) then
        for i = 1, #near // 2 do near[i], near[#near + 1 - i] = near[#near + 1 - i], near[i] end
    end
    while #near > quota do table.remove(near) end
    free = near
    Build.glide(free, buildReach() - 0.15, false, false, live, function(t)
        if invCount(seed) <= 0 then return false end
        if fgIdAt(t.x, t.y) ~= 0 then return true end
        sendSetTile("fg", t.x, t.y, seed)
        pcall(function() Refs.Inv:remove(seed, 1) end)
        Build.Planted += 1
        Build.Seen[t.idx] = workspace:GetServerTimeNow()
        Build.Status = ("Tanam (%d,%d)"):format(t.x, t.y)
        skipTile(Build.FieldSkip, t.idx, 1.5) -- tunggu server
        task.wait(0.06)
        return true
    end, function(t) skipTile(Build.FieldSkip, t.idx, 60) end)
    waitAuto(State.PlaceMs)
    return true
end

function Build.putPass(P, k, live)
    local list = {}
    for _, t in ipairs(Build.missing(P, k)) do
        local it = ItemDB[fgIdAt(t.x, t.y)]
        if it and it.kind == "seed" then
            skipTile(Build.Skip, t.idx, 10) -- pohon jangan dirusak
        else
            list[#list + 1] = t
        end
    end
    if not playerState() or #list == 0 then waitAuto(100); return end
    list = Build.sweepOrder(list, "pasang")
    Build.glide(list, buildReach() - 0.15, true, false, live, function(t)
        if invCount(Build.BlockId) <= Build.Reserve then return false end
        if fgIdAt(t.x, t.y) ~= 0 and not Build.open(t.x, t.y, live) then
            skipTile(Build.Skip, t.idx, 60)
            return true
        end
        local cur = playerState()
        if cur and placeBuild(t, cur) then
            skipTile(Build.Skip, t.idx, 1.5) -- tunggu server
            task.wait(math.max(State.PlaceMs, 140) / 1000) -- jeda penuh supaya tidak ditolak server
        else
            skipTile(Build.Skip, t.idx, 5) -- gagal pasang: lanjut tile lain dulu
        end
        return true
    end, function(t) skipTile(Build.Skip, t.idx, 10) end)
    waitAuto(State.PlaceMs)
end

-- Jalan 1 kali lurus dari ujung ke ujung baris k sambil pasang (dir 1 = ke kanan, -1 = ke kiri).
-- Kecepatan jalan disamakan dengan jeda pasang supaya tidak perlu berhenti tiap block.
function Build.walkPlace(P, k, dir, live)
    local y, cols = P.rows[k], P.cols[k]
    local n = #cols
    if n == 0 then return false end
    local R = buildReach() - 0.15
    local todo = Build.missing(P, k)
    if #todo == 0 then return true end
    local first = dir > 0 and todo[1].x or todo[#todo].x
    local endX = (dir > 0 and todo[#todo].x or todo[1].x) + 0.5
    Build.Status = ("Ke ujung baris y %d"):format(y)
    if not Build.reach(first, y, R, true, live) then return false end
    local s, w = playerState(), Refs.World
    if not s or not w then return false end
    local cy = floor(s.y - 0.475)
    local interval = math.max(State.PlaceMs, 140) / 1000
    local oldScale = w.speedScale or 1
    local slow = math.min(oldScale, math.clamp(0.8 / (interval * 7.2), 0.25, 0.8))
    local sent, nextAt, lastX, movedAt = {}, 0, s.x, os.clock()
    AutoInput.active = true
    while live() do
        s = playerState()
        if not s or s.dead or (s.grounded and floor(s.y - 0.475) ~= cy) then break end
        local now = os.clock()
        local target, pending = nil, false
        for i = 1, n do
            local x = cols[dir > 0 and i or n + 1 - i]
            local idx = y * P.W + x
            if not sent[x] and not Build.done(x, y) and not skipped(Build.Skip, idx, now) then
                local it = ItemDB[fgIdAt(x, y)]
                if not (it and it.kind == "seed") then -- pohon jangan dirusak
                    pending = true
                    if stateReaches(s, x, y, R) and not overlapsPlayer(x, y, s) then
                        target = { x = x, y = y, idx = idx }
                        break
                    end
                end
            end
        end
        if pending and invCount(Build.BlockId) <= (Build.Reserve or 0) then break end
        if target and now >= nextAt then
            if fgIdAt(target.x, y) ~= 0 then
                releaseInput()
                if not Build.open(target.x, y, live) then skipTile(Build.Skip, target.idx, 60) end
                movedAt = os.clock()
            else
                if not placeBuild(target, s) then skipTile(Build.Skip, target.idx, 1) end
                sent[target.x] = true
                nextAt = now + interval
            end
        end
        local arrived = (endX - s.x) * dir <= 0.3
        -- tahan sebentar kalau tile yang belum terpasang hampir tertinggal di belakang
        local hold = target ~= nil and (target.x + 0.5 - s.x) * dir < -(R - 1.4)
        if arrived and not target then break end
        if abs(s.x - lastX) > 0.08 or hold then lastX, movedAt = s.x, now end
        local ahead = not s.grounded or Build.standable(floor(s.x + dir * 0.7), cy)
        if now - movedAt > 0.8 or (not ahead and not target) then break end -- mentok / lantai bolong
        local walk = not arrived and not hold and ahead
        w.speedScale = pending and slow or math.min(oldScale, 0.8) -- cek ulang tanpa yang kosong: lebih cepat
        AutoInput.left, AutoInput.right = walk and dir < 0, walk and dir > 0
        if not frame() then break end
    end
    releaseInput()
    w.speedScale = oldScale
    return true
end

-- Pasang 1 baris: jalan sekali sambil pasang, lalu jalan sekali lagi ke ujung satunya untuk cek.
function Build.putStep(P, k, live)
    local s = playerState()
    local cols = P.cols[k]
    if not s or #cols == 0 then waitAuto(100); return end
    local todo = Build.missing(P, k)
    if #todo == 0 then return end
    local dir = (abs(todo[1].x + 0.5 - s.x) <= abs(todo[#todo].x + 0.5 - s.x)) and 1 or -1
    Build.Lane.pasang = nil
    for pass = 1, 2 do
        if not live() then return end
        Build.walkPlace(P, k, pass == 1 and dir or -dir, live)
        -- tunggu server; block yang ditolak akan hilang lagi dan terbaca kosong
        if not live() or not waitAuto(700) then return end
        local now = os.clock()
        for _, x in ipairs(cols) do
            local idx = P.rows[k] * P.W + x
            local untilAt = Build.Skip[idx]
            if untilAt and untilAt - now <= 10 then Build.Skip[idx] = nil end
        end
        if #Build.missing(P, k) == 0 then return end -- sudah penuh: tidak perlu jalan balik
        if invCount(Build.BlockId) <= (Build.Reserve or 0) then return end
    end
    -- masih ada yang tidak terjangkau sambil jalan: datangi satu per satu
    for _ = 1, 2 do
        for _, x in ipairs(cols) do Build.Skip[P.rows[k] * P.W + x] = nil end
        if not live() or #Build.missing(P, k) == 0 or invCount(Build.BlockId) <= (Build.Reserve or 0) then return end
        Build.putPass(P, k, live)
    end
end

-- Jumlah block yang masih tergeletak di lahan
function Build.looseBlocks(P)
    local n = 0
    for _, d in ipairs(Drops.snapshot()) do
        if d.id == Build.BlockId and d.x >= P.x0 and d.x < P.x1 + 1
            and d.y >= P.rows[1] - 1 and d.y < P.rows[P.K] + 2 then
            n += d.n or 0
        end
    end
    return n
end

-- Drop yang terkubur di dalam block Dirt Farm
function Build.buriedDrops(P)
    local out = {}
    for _, d in ipairs(Drops.snapshot()) do
        local x, y = floor(d.x), floor(d.y)
        if d.uid and not d.display and (d.n or 0) > 0 and (d.armed ~= false or d.id == 112)
            and fgIdAt(x, y) == Build.BlockId and canBreak(Build.BlockId) and canWorkAt(x, y)
            and (d.id == 112 or (invCount(d.id) < 200 and Drops.room(d.id) ~= 0))
            and (Build.BuryTry[d.uid] or 0) < 3 and not Build.stashed(x, y) then
            out[#out + 1] = d
        end
    end
    return out
end

-- Pecah block-nya dulu; drop diambil oleh vacuum, block dipasang lagi oleh putStep
function Build.cleanBuried(P, live)
    local d = Build.buriedDrops(P)[1]
    if not d then return false end
    local x, y = floor(d.x), floor(d.y)
    Build.BuryTry[d.uid] = (Build.BuryTry[d.uid] or 0) + 1
    Build.Status = ("Rapikan drop di dalam block (%d,%d)"):format(x, y)
    if Build.reach(x, y, punchReach() - 0.15, false, live) and Build.open(x, y, live) then
        Drops.waitSpawn({ { x = x, y = y } })
        Build.VacSkip[d.uid], Build.VacTry[d.uid] = nil, nil
    else
        waitAuto(300)
    end
    return true
end

-- Respawn ke pintu putih (keluar lalu masuk lagi ke world yang sama)
function Build.respawn(live, text)
    local home = Guard.worldName()
    if home == "" then return false end
    Build.Status = text
    releaseInput()
    Pabrik.Traveling = true
    pcall(goWorld, home, nil)
    if live() and Guard.worldName() ~= home then pcall(goWorld, home, nil) end
    local t0 = os.clock()
    while live() and os.clock() - t0 < 10 do
        local s = playerState()
        if s and not s.dead and s.grounded then break end
        task.wait(0.2)
    end
    Pabrik.Traveling = false
    Land.Cache = nil
    Build.Lane, Build.VacSkip, Build.VacTry, Build.BuryTry = {}, {}, {}, {}
    return Guard.worldName() == home
end

-- Block & seed habis: tunggu di spawn, ambil otomatis begitu ada yang muncul di world
function Build.waitSupply(P, seed, live)
    while live() do
        task.wait()
        if invCount(Build.BlockId) > 0 or (seed and invCount(seed) > 0) then return true end
        local s = playerState()
        local best, bd = nil, nil
        for _, d in ipairs(Drops.snapshot()) do
            if s and (d.id == Build.BlockId or d.id == seed) and Build.wantDrop(P, d) then
                local dist = abs(d.x - s.x) + abs(d.y - s.y) * 3
                if not bd or dist < bd then best, bd = d, dist end
            end
        end
        if best then
            local x, y = floor(best.x), floor(best.y)
            Build.Status = ("Ambil dirt / seed (%d,%d)"):format(x, y)
            local spot = Build.standable(x, y) and { x = x, y = y } or Build.spotFor(x, y, 1.2, false)
            if spot and Build.walkRows(spot.x, spot.y, live) then
                Move.visitDrop(best, function() return not live() end)
            end
            if Drops.key(Drops.list, best) ~= nil then
                Build.VacSkip[best.uid] = os.clock() + 5
                waitAuto(500)
            end
        elseif not Build.cleanBuried(P, live) then
            Build.Status = "Menunggu dirt / seed di world"
            waitAuto(1000)
        end
    end
    return false
end

-- Anti diam: 8 detik tanpa kemajuan & tidak pindah tile -> reset rencana lalu geser
function Build.unstick()
    local s = playerState()
    if not s then return end
    local x, y = floor(s.x), floor(s.y - 0.475)
    local work = table.concat({ State.Broken, State.Collected, Build.Placed, Build.Planted,
        Build.Harvested, Build.Dug }, ",")
    local sig = x .. "," .. y .. "," .. work
    if sig ~= Build.Sig or string.find(Build.Phase, "^Menunggu") then
        Build.Sig, Build.SigAt = sig, os.clock()
        return
    end
    if os.clock() - Build.SigAt < 8 or not s.grounded then return end
    Build.SigAt = os.clock()
    notify("Dirt Farm", "Karakter diam, cari jalan ulang", 4)
    releaseInput()
    AutoInput.active = true
    table.clear(Build.Skip)
    table.clear(BuildFail)
    table.clear(BadEdge)
    Reach, Build.Route, Build.TpFails = nil, nil, 0
    for _, dx in ipairs({ 1, -1, 2, -2 }) do
        if Build.standable(x + dx, y) and execWalk(x + dx, y) then break end
    end
end

-- Pohon matang yang sudah dalam jangkauan langsung dipanen, tidak menunggu giliran
function Build.doNow(P, seed, live)
    local s = playerState()
    if not s or not s.grounded or not seed or invCount(seed) >= 200 or invCount(Build.BlockId) >= 200 then return end
    for _, t in ipairs((Build.treeScan(P, seed))) do
        local cur = playerState()
        if not live() or not cur or not cur.grounded then return end
        if stateReaches(cur, t.x, t.y, punchReach() - 0.15) then
            for _ = 1, 30 do
                local r = Build.punch(t.x, t.y, false, live)
                if r == nil then break end
                if r == "broke" or fgIdAt(t.x, t.y) ~= seed then
                    Build.Harvested += 1
                    break
                end
            end
        end
    end
end

-- Sisa sedikit tile: datangi, pasang langsung, cek hasilnya. Kalau gagal, sebutkan alasannya
function Build.lastMile(P, k, live)
    local t = Build.missing(P, k)[1]
    if not t then return end
    local function giveUp(why)
        notify("Dirt Farm", ("Tile (%d,%d): %s"):format(t.x, t.y, why), 6)
        Build.Status = why
        skipTile(Build.Skip, t.idx, 30)
    end
    local id = fgIdAt(t.x, t.y)
    local it = id ~= 0 and ItemDB[id]
    if it and it.kind == "seed" then return giveUp("masih ada pohon di situ") end
    local R = buildReach() - 0.1
    local function ready()
        local s = playerState()
        return s and s.grounded and stateReaches(s, t.x, t.y, R) and not overlapsPlayer(t.x, t.y, s)
    end
    if not ready() then
        local spot = Build.spotFor(t.x, t.y, R - 0.2, true)
        if not spot then return giveUp("tidak ada tempat berdiri di dekatnya") end
        Build.Status = ("Ke tile terakhir (%d,%d)"):format(t.x, t.y)
        if not walkTo(spot.x, spot.y, 45, function() return not live() end) then Build.tp(spot.x, spot.y, live) end
        if not live() then return end
        if not ready() then return giveUp("belum bisa dijangkau") end
    end
    if id ~= 0 and not Build.open(t.x, t.y, live) then return giveUp("isinya tidak bisa dipecah") end
    if not placeOk(t.x, t.y) then return giveUp("game tidak mengizinkan pasang di situ") end
    sendSetTile("fg", t.x, t.y, Build.BlockId)
    pcall(function() Refs.Inv:remove(Build.BlockId, 1) end)
    waitAuto(900)
    if Build.done(t.x, t.y) then
        Build.Placed += 1
        Build.Status = ("Terpasang (%d,%d)"):format(t.x, t.y)
    else
        giveUp("pemasangan ditolak server")
    end
end

-- Tugas dikunci sampai selesai supaya tidak mondar-mandir:
--   "ambil"  : ambil semua drop (baris per baris) sampai habis / tas penuh
--   "panen"  : panen semua pohon siap, lalu "ambil"
--   "kerja"  : pecah celah -> tanam / pasang sampai block habis
function Build.smartLoop(runId)
    local function live() return Build.Running and alive() and Build.RunId == runId end
    local seed = seedOfBlock(Build.BlockId)
    local o = { seed = seed, block = Build.BlockId, live = live }
    local job, carved, waitFrom = "ambil", false, nil
    local retries, checked = 0, false
    local bestNeed, reportAt = math.huge, 0
    Build.VacSkip, Build.VacTry, Build.Seen, Build.Lane, Build.TpFails = {}, {}, {}, {}, 0
    Build.FullUntil, Build.Miss, Build.RespawnAt = {}, {}, 0
    Build.DropTries, Build.Unreach, Build.RespawnWindow = {}, {}, 0
    Build.stashFile(false)
    Build.BuryTry = {}
    Build.Sig, Build.SigAt, Build.RespawnTried = nil, os.clock(), {}
    local yield, batch = 3, nil -- perkiraan block per pohon, dikoreksi dari hasil panen asli
    notify("Bangun Dirt Farm", "Logika v24: clear world, simpan seed, name changer", 5)
    while live() do
        task.wait()
        local P = Build.plan()
        if not P then
            Build.stop("Tidak ada baris Dirt Farm di world ini")
            break
        end
        Build.ActivePlan = P
        if Build.trashFull(Build.isCaveItem, live) then continue end
        Build.unstick()
        if Land.Picture and Build.recover(P, live) then continue end
        if Build.lavaStep(P, live) then continue end
        if Build.Surface == nil then Build.Surface = Build.findSurface(P) end
        -- seed penuh: simpan di tempat aman
        if seed and invCount(seed) >= 200 and os.clock() >= (Build.StashOffUntil or 0)
            and Build.stashSeed(P, seed, live) then continue end

        if job == "ambil" then
            Build.Phase = "Ambil drop"
            if Build.vacuum(P, live) then continue end
            if Build.cleanBuried(P, live) then continue end
            job = "kerja"
        end
        local ready, growing, nextIn = Build.treeScan(P, seed)
        if job == "panen" then
            if #ready > 0 then
                Build.Phase = ("Panen: %d pohon siap"):format(#ready)
                Build.harvest(ready, seed, live, P)
            else
                job = "ambil"
            end
            continue
        end

        local carve = Build.carveList(P)
        local info = landInfo(Build.BlockId, P, carve)
        Build.Info, Build.InfoAt = info, os.clock()
        if info.need < bestNeed then bestNeed, retries = info.need, 0 end -- ada kemajuan
        if os.clock() >= reportAt then -- laporan progres berkala
            reportAt = os.clock() + 30
            local low = Build.lowestMissing(P)
            notify("Dirt Farm", ("Terpasang %d, kurang %d, belum dipecah %d%s"):format(info.done, info.need, #carve,
                low and (", sekarang baris y " .. P.rows[low]) or ""), 5)
        end
        -- 1) pecah celah sampai selesai, baru ambil hasilnya
        if #carve > 0 then
            Build.Reserve = 0
            Build.Phase = ("Pecah: sisa %d tile"):format(#carve)
            if Build.carveStep(P, carve, live) ~= "none" then
                carved, checked = true, false
                continue
            end
        end
        if carved then
            carved, job = false, (invCount(Build.BlockId) == 0) and "ambil" or "kerja"
            continue
        end
        -- belajar dari panen terakhir: 1 pohon menghasilkan berapa block
        if batch then
            local trees = Build.Harvested - batch.harvested
            local gain = invCount(Build.BlockId) + Build.looseBlocks(P) - batch.blocks
            if trees > 0 and gain > 0 and invCount(Build.BlockId) < 200 then
                yield = math.clamp(gain / trees, 0.5, 12)
            end
            batch = nil
        end
        local have = invCount(Build.BlockId)
        local seeds = seed and invCount(seed) or 0
        local k = Build.lowestMissing(P)
        Build.Reserve = (seed and k and seeds == 0 and growing == 0 and #ready == 0 and info.need > have)
            and Build.RESERVE or 0
        -- bersihkan dulu semua drop di world sebelum pasang / tanam
        if (have == 0 or info.need == 0) and (#Build.pendingDrops(P) > 0 or #Build.buriedDrops(P) > 0) then
            job = "ambil"
            continue
        end
        -- 2) selama punya block: pasang terus
        if k and have > Build.Reserve then
            Build.Phase = ("Pasang: sisa %d tile, punya %d"):format(info.need, have)
            if info.need <= 5 then
                Build.lastMile(P, k, live)
            else
                Build.putStep(P, k, live)
            end
            checked, waitFrom = false, nil
            continue
        end
        -- 3) block habis: ambil dulu sisa drop yang tertinggal
        if #Build.pendingDrops(P) > 0 then
            job = "ambil"
            continue
        end
        -- 4) tanam HANYA kalau block benar-benar habis (atau tinggal membereskan pohon)
        local empty = have <= Build.Reserve or info.need == 0
        local deficit = info.need - have
        -- 2x lipat (maks 60 pohon), dibatasi sisa muat tas (200) supaya hasil panen tidak tercecer
        local goal = math.min(60, 2 * math.ceil(math.max(0, deficit) / yield), math.ceil(math.max(0, 200 - have) / yield))
        local want = empty and (goal - (#ready + growing)) or 0
        if seed and seeds > 0 and want > 0 then
            Build.Phase = ("Tanam %d pohon (kurang %d block)"):format(math.min(want, seeds), deficit)
            if Build.plantStep(P, seed, live, want) then checked = false; continue end
        end
        -- 5) panen sekaligus: tunggu semua matang (paling lama 40 detik)
        if empty and (#ready > 0 or growing > 0) then
            waitFrom = waitFrom or os.clock()
            -- block sudah habis: pohon yang matang langsung dipanen
            if #ready > 0 then
                batch = { harvested = Build.Harvested, blocks = have + Build.looseBlocks(P) }
                job, waitFrom, checked = "panen", nil, false
                Build.Lane.panen = nil -- mulai panen dari baris terdekat
            else
                Build.Phase = ("Menunggu %d pohon"):format(growing)
                Build.Status = ("Menunggu %d pohon matang (%s)"):format(growing, nextIn and waitText(nextIn) or "-")
                waitAuto(200) -- scan sering supaya pohon matang cepat diambil
            end
            continue
        end
        if k and seed and seeds == 0 and have > 0 then
            Build.Phase, Build.Status = "Cari seed (pasang-pecah)", "Cari seed (pasang-pecah)"
            Build.Reserve = 0
            if not Build.bootstrap(o) then waitAuto(1000) end
            checked = false
        elseif info.need > 0 and have <= 0 and seeds <= 0 then
            Build.Phase = "Menunggu dirt / seed"
            Build.respawn(live, "Dirt & seed habis, respawn ke pintu putih")
            if live() and not Build.takeStash(P, seed, live) then Build.waitSupply(Build.plan() or P, seed, live) end
            job, checked, retries = "ambil", false, 0
        elseif (info.need > 0 or #carve > 0) and retries < 6 then
            -- masih ada yang belum beres: scan ulang dari awal, jangan tanam dulu
            retries += 1
            Build.Status = ("Cek ulang: kurang %d tile (percobaan %d)"):format(info.need, retries)
            table.clear(Build.Skip)
            table.clear(Build.FieldSkip)
            table.clear(BuildFail)
            table.clear(BadEdge)
            Reach = nil
            Build.TpFails = 0
            waitAuto(800)
        elseif not checked then
            -- pengecekan terakhir: ambil semua drop yang tersisa
            checked, job = true, "ambil"
            table.clear(Build.VacSkip)
            table.clear(Build.VacTry)
        elseif info.need > 0 then
            -- jangan pernah bilang "selesai" kalau masih ada yang kosong
            local where = k
            if not where then
                table.clear(Build.Skip)
                where = Build.lowestMissing(P)
            end
            local m = where and Build.missing(P, where)[1]
            Build.stop(("Dirt Farm BELUM selesai, macet: kurang %d tile%s"):format(info.need,
                m and (", mis. (%d,%d)"):format(m.x, m.y) or ""))
            break
        else
            local note = ""
            if #carve > 0 then
                note = (", %d tile belum terpecah, mis. (%d,%d)"):format(#carve, carve[1].x, carve[1].y)
            end
            Build.respawn(live, "Semua selesai, respawn ke pintu putih")
            if not live() then break end
            Build.stop("Dirt Farm selesai (" .. info.done .. " block" .. note .. ")")
            if Build.ThenPabrik then
                if not Pabrik.SeedId then Pabrik.SeedId = seed end
                Pabrik.start()
            end
            break
        end
    end
    releaseInput()
end

-- SIMPAN SEED: taruh di luar lahan dekat pintu, tutup dirt, ambil lagi kalau dirt & seed habis
function Build.stashed(x, y)
    for i, e in ipairs(Build.Stash or {}) do
        if e.x == x and e.y == y and e.world == Guard.worldName() then return i end
    end
end

-- Tile yang dilewati karakter: lorong lahan dan kolom untuk naik / turun
function Build.onRoute(P, x, y)
    local m = math.max(Build.margin(), 1)
    local left, right = P.x0 + m - 1, P.x1 - m + 1
    local top, bottom = P.rows[1] - 3, P.rows[P.K]
    if y < top or y > bottom then return false end
    if x == left or x == right then return true end -- kolom lompat
    if x < left or x > right then return false end -- kantong buntu di ujung
    return true
end

function Build.stashSpot(P)
    local s, w = playerState(), Refs.World
    if not s or not w then return nil end
    local sp = w.spawn
    local best, bd = nil, nil
    for y = 1, w.h - 2 do
        for x = 0, w.w - 1 do
            if Build.standable(x, y) and fgIdAt(x, y) == 0 and not Build.onRoute(P, x, y) and not Build.stashed(x, y)
                and not (sp and abs(sp.X - x) <= 2 and abs(sp.Y - y) <= 2) then
                -- harus ada tempat berdiri di sebelahnya untuk menjatuhkan item
                local side = nil
                for _, dx in ipairs({ 1, -1 }) do
                    if Build.standable(x + dx, y) then side = x + dx break end
                end
                if side then
                    local d = abs(x + 0.5 - s.x) + abs(y + 0.5 - s.y) * 3
                    if not bd or d < bd then best, bd = { x = x, y = y, side = side }, d end
                end
            end
        end
    end
    return best
end

function Build.stashFile(save)
    if type(writefile) ~= "function" or type(readfile) ~= "function" or type(isfile) ~= "function" then return end
    pcall(function()
        local http = game:GetService("HttpService")
        local path = "xoercy_simpanan_" .. LocalPlayer.UserId .. ".json"
        if save then
            writefile(path, http:JSONEncode(Build.Stash or {}))
        elseif not Build.Stash and isfile(path) then
            Build.Stash = http:JSONDecode(readfile(path))
        end
    end)
end

function Build.stashSeed(P, seed, live)
    local n = invCount(seed) - 60 -- sisakan 60 untuk ditanam
    if n <= 0 or invCount(Build.BlockId) < 1 then return false end
    Build.StashOffUntil = os.clock() + 120
    Build.Phase = "Simpan seed"
    if not Build.stashSpot(P) then
        notify("Dirt Farm", "Tidak ada tempat simpan di luar jalur, seed tetap di tas", 6)
        return false
    end
    if not Build.respawn(live, "Seed penuh, respawn untuk menyimpan") or not live() then return true end
    local function cancel() return not live() end
    local spot = Build.stashSpot(P)
    -- berdiri di sebelah tempat simpan, menghadap ke sana
    if not spot or not walkTo(spot.side, spot.y, 45, cancel) then
        notify("Dirt Farm", "Belum ada tempat aman untuk simpan seed", 5)
        return true
    end
    local old = {}
    for _, d in ipairs(Drops.snapshot()) do old[d.uid] = true end
    Pabrik.Traveling = true -- jeda collect selama drop
    local was = AutoInput.active
    AutoInput.active, AutoInput.left, AutoInput.right = true, spot.x < spot.side, spot.x > spot.side
    task.wait(0.06)
    releaseInput()
    AutoInput.active = was
    task.wait(0.25)
    local got = dropItems(seed, n, live)
    waitAuto(1200)
    local x, y = nil, nil
    for _, d in ipairs(Drops.snapshot()) do
        if d.id == seed and not old[d.uid] then x, y = floor(d.x), floor(d.y) break end
    end
    -- drop jatuh di jalur jalan: jangan ditutup, nanti diambil lagi
    if x and Build.onRoute(P, x, y) then x = nil end
    if x and got > 0 then
        local function overlap()
            local s = playerState()
            return not s or overlapsPlayer(x, y, s)
        end
        if overlap() then
            local side = Build.spotFor(x, y, buildReach() - 0.3, true)
            if side then walkTo(side.x, side.y, 10, function() return not live() end) end
        end
        Build.Stash = Build.Stash or {}
        table.insert(Build.Stash, { x = x, y = y, world = Guard.worldName() })
        Build.stashFile(true)
        if not overlap() and fgIdAt(x, y) == 0 then
            sendSetTile("fg", x, y, Build.BlockId)
            pcall(function() Refs.Inv:remove(Build.BlockId, 1) end)
            waitAuto(900)
        end
        notify("Dirt Farm", ("Simpan %d seed di (%d,%d)%s"):format(got, x, y,
            fgIdAt(x, y) ~= 0 and ", sudah ditutup dirt" or ", BELUM tertutup"), 8)
    else
        notify("Dirt Farm", "Drop seed gagal, dicoba lagi nanti", 5)
    end
    Pabrik.Traveling = false
    return true
end

function Build.takeStash(P, seed, live)
    for i = #(Build.Stash or {}), 1, -1 do
        local e = Build.Stash[i]
        if e.world == Guard.worldName() and live() then
            Build.Phase, Build.Status = "Ambil simpanan seed", ("Buka simpanan (%d,%d)"):format(e.x, e.y)
            if Build.reach(e.x, e.y, punchReach() - 0.15, false, live)
                and (fgIdAt(e.x, e.y) == 0 or Build.open(e.x, e.y, live)) then
                waitAuto(600)
                local before = invCount(seed)
                local found = false
                for _, d in ipairs(Drops.snapshot()) do
                    if d.id == seed and floor(d.x) == e.x and floor(d.y) == e.y then
                        found = true
                        if walkTo(e.x, e.y, 15, function() return not live() end) or playerState() then
                            Move.visitDrop(d, function() return not live() end)
                        end
                        break
                    end
                end
                waitAuto(600)
                if not found and Drops.list then
                    table.remove(Build.Stash, i)
                    Build.stashFile(true)
                end
                if invCount(seed) > before then
                    if found then table.remove(Build.Stash, i) end
                    Build.stashFile(true)
                    return true
                end
            end
        end
    end
    return false
end

-- TRASH: pakai fungsi trash game. Dianggap berhasil hanya kalau jumlah di tas berkurang.
Build.TrashNames = { "onTrash", "onRecycle", "onTrashItem", "onRecycleItem" }

function Build.gameFunctions()
    local out = {}
    for label, src in pairs({ Hud = Refs.Hud, Menu = Refs.Menu, World = Refs.World }) do
        if type(src) == "table" then
            for k, v in pairs(src) do
                if type(v) == "function" then out[#out + 1] = label .. "." .. tostring(k) end
            end
        end
    end
    table.sort(out)
    return table.concat(out, "\n")
end

function Build.trash(id, n, live)
    if n <= 0 or Refs.protectedItem(id) or os.clock() < (Build.TrashOffUntil or 0) then return false end
    local hud = Refs.Hud
    for _, name in ipairs(Build.TrashNames) do
        local f = hud and rawget(hud, name)
        if type(f) == "function" then
            local before = invCount(id)
            local ok = pcall(f, id, n)
            local t0 = os.clock()
            while ok and live() and os.clock() - t0 < 2.5 do
                if invCount(id) < before then
                    Build.Status = ("Trash %s x%d"):format(itemName(id), before - invCount(id))
                    return true
                end
                task.wait(0.05)
            end
        end
    end
    Build.TrashOffUntil = os.clock() + 120
    local clip = setclipboard or toclipboard
    if clip then pcall(clip, Build.gameFunctions()) end
    notify("Trash gagal", "Fungsi trash game belum cocok. Daftar fungsi game sudah disalin, kirim ke pembuat script", 10)
    return false
end

function Build.isCaveItem(id)
    if id == Build.BlockId or id == seedOfBlock(Build.BlockId) then return false end
    return (" " .. string.lower(itemName(id)) .. " "):find(" cave ") ~= nil
end

function Build.itemFull(id)
    local n = invCount(id)
    return n > 0 and (n >= 200 or Drops.room(id) == 0)
end

-- Trash 1 item yang penuh dan lolos filter. true = ada yang dibuang
function Build.trashFull(filter, live)
    for _, slot in ipairs(Refs.inventoryEntries()) do
        local id = slot.id
        if id ~= 112 and filter(id) and Build.itemFull(id) and Build.trash(id, invCount(id), live) then return true end
    end
    return false
end

-- Clear World: ambil semua drop; item yang penuh di-trash dulu lalu diambil lagi
function Build.clearPickup(live)
    local started = os.clock()
    while live() and os.clock() - started < 60 do
        for _, d in ipairs(Drops.snapshot()) do
            if d.id ~= 112 and (d.n or 0) > 0 and Build.itemFull(d.id) and Build.trash(d.id, invCount(d.id), live) then
                Build.FullUntil[d.id] = 0
            end
        end
        if not Build.vacuum(nil, live) then return end
        task.wait()
    end
end

-- CLEAR WORLD: hanya memecah dirt, rock, lava, cave. Satu tile satu per satu, dipastikan hancur
function Build.clearMatch(id, layer)
    if not id or id == 0 or not canBreak(id) then return false end
    local it = ItemDB[id]
    if not it or it.kind == "seed" then return false end
    if layer == "fg" and Build.isLava(id) then return true end
    local name = " " .. string.lower(itemName(id)) .. " "
    if layer == "bg" then return name:find("cave") ~= nil or name:find(" dirt ") ~= nil end
    return name:find(" dirt ") ~= nil or name:find(" rock ") ~= nil or name:find(" lava ") ~= nil
        or name:find(" cave ") ~= nil
end

function Build.clearScan(skip)
    local w, list = Refs.World, {}
    if not w then return list end
    local spawn = w.spawn
    for y = 0, w.h - 1 do
        for x = 0, w.w - 1 do
            if (Build.clearMatch(fgIdAt(x, y), "fg") or (fgIdAt(x, y) == 0 and Build.clearMatch(tileAt("bg", x, y), "bg")))
                and not (spawn and spawn.X == x and spawn.Y == y) and not Build.stashed(x, y) then
                local key = y * w.w + x
                if (skip[key] or 0) <= os.clock() then list[#list + 1] = { x = x, y = y, key = key } end
            end
        end
    end
    return list
end

-- Arah sapu satu baris: mulai dari ujung yang paling dekat, lalu dipegang sampai baris habis.
-- Hasilnya zig-zag: kiri -> kanan, turun, kanan -> kiri, turun, dst.
function Build.snakeDir(state, row, minX, maxX, s)
    if state.row ~= row then
        state.row = row
        state.dir = (abs(s.x - (minX + 0.5)) <= abs(s.x - (maxX + 0.5))) and 1 or -1
    end
    return state.dir
end

function Build.clearStart()
    if Build.Clearing then return end
    Build.abStop("Dihentikan karena Clear World dimulai")
    if Build.Running then Build.stop() end
    if Build.Putting then Build.putStop("Dihentikan karena Clear World dimulai") end
    local err
    if not Refs.World then
        err = "Tekan Hubungkan ke game dulu"
    elseif not OrigIsDown and not AutoInput.bindMenu() then
        err = AutoInput.Error or "Kontrol gerak game belum terhubung"
    end
    if err then
        if UI.ClearToggle then UI.exec(function() UI.ClearToggle:Set(false) end) end
        return notify("Clear World", err, 5)
    end
    Build.Clearing, Build.ActivePlan = true, nil
    Build.CW.Rejected = 0
    table.clear(Build.CW.Active)
    Build.ClearId = (Build.ClearId or 0) + 1
    local run, world = Build.ClearId, Refs.World
    local function live() return Build.Clearing and Build.ClearId == run and alive() and Refs.World == world end
    local function cancel() return not live() end
    autoBegin()
    task.spawn(function()
        local skip, fails, sweep = {}, {}, {}
        local function fail(t, why)
            fails[t.key] = (fails[t.key] or 0) + 1
            skip[t.key] = os.clock() + (fails[t.key] >= 3 and 1e9 or 0.4)
            Build.Status = ("(%d,%d) %s"):format(t.x, t.y, why)
        end
        local function range() return math.min(3, punchReach()) - 0.08 end
        local function reaches(x, y)
            local s = playerState()
            return s ~= nil and stateReaches(s, x, y, range())
        end
        Build.VacSkip, Build.VacTry, Build.DropTries, Build.Unreach = {}, {}, {}, {}
        Build.Miss, Build.FullUntil, Build.Lane = {}, {}, {}
        Build.ClearMaxY = nil
        Build.stashFile(false)
        local hits, climbs, stagnant, lastLeft = {}, {}, 0, math.huge
        local moveFails = 0

        -- tile di bawah kaki? kedua = aman dipecah
        local function footing(s, t)
            local footRow = floor(s.y + 0.01)
            local foot = t.y == footRow and t.x >= floor(s.x - 0.3) and t.x <= floor(s.x + 0.2999)
            return foot, not foot or fallAfterBreak(s, t.x, footRow) ~= nil
        end
        local function usable(t)
            local s = playerState()
            if not s or not s.grounded or not stateReaches(s, t.x, t.y, range()) then return false end
            local _, safe = footing(s, t)
            return safe
        end
        local function hit(t)
            hits[t.key] = (hits[t.key] or 0) + 1
            if hits[t.key] > 40 then
                fails[t.key], hits[t.key] = 3, 0
                Build.Status = ("(%d,%d) tidak hancur, dicoba lagi nanti"):format(t.x, t.y)
                return
            end
            Build.Status = ("Break (%d,%d)"):format(t.x, t.y)
            Build.cwBurst(t, live, range(), skip, world)
        end
        -- cari tempat berdiri yang menjangkau salah satu tile, lalu jalan ke sana
        local function go(s, list, useBlock)
            if #list == 0 then return false end
            local goals = {}
            for _, t in ipairs(list) do goals[t.key] = true end
            local sx, sy = startNode(s)
            local path = astar(sx, sy, goals, list[1].x, list[1].y, range() - 0.1, useBlock)
            if not path or #path == 0 or not live() then return false end
            Build.Status = (useBlock and "Naik pakai pijakan ke (%d,%d)" or "Jalan ke (%d,%d)"):format(list[1].x, list[1].y)
            local ok = followPath(path, cancel)
            releaseInput()
            if not ok and live() then
                moveFails = (moveFails or 0) + 1
                if moveFails >= 4 then fail(list[1], "jalan gagal terus"); moveFails = 0 end
                waitAuto(200)
            else
                moveFails = 0
            end
            return true
        end

        local function walk(x, y)
            local s = playerState()
            if s and s.grounded and floor(s.x) == x and floor(s.y - 0.475) == y then return true end
            return walkTo(x, y, 20, cancel)
        end
        local rowNow, dir, moves = nil, 1, {}
        while live() do
            task.wait()
            AutoInput.active = true
            -- 1) scan SELURUH world
            local all = Build.clearScan({})
            if #all == 0 then
                Build.ClearMaxY = nil
                Build.clearPickup(live)
                task.wait(1.5) -- scan konfirmasi
                if #Build.clearScan({}) == 0 then break end
                continue
            end
            local s = playerState()
            if not s or s.dead or not s.grounded then task.wait(0.1) continue end

            -- permukaan rata = baris pertama yang isinya minimal 80% dari baris terpadat
            local count, most = {}, 0
            for _, t in ipairs(all) do
                count[t.y] = (count[t.y] or 0) + 1
                most = math.max(most, count[t.y])
            end
            local flat = world.h
            for y, n in pairs(count) do
                if n >= most * 0.8 and y < flat then flat = y end
            end

            local open = {}
            for _, t in ipairs(all) do
                if (fails[t.key] or 0) < 3 and canWorkAt(t.x, t.y) then open[#open + 1] = t end
            end
            if #open == 0 then
                stagnant = (#all < lastLeft) and 0 or stagnant + 1
                lastLeft = #all
                if stagnant >= 5 then break end
                table.clear(fails)
                table.clear(skip)
                table.clear(hits)
                table.clear(moves)
                table.clear(BadEdge)
                Reach, rowNow = nil, nil
                Build.Status = ("Scan ulang, sisa %d"):format(#all)
                Build.ClearMaxY = nil
                Build.clearPickup(live)
                waitAuto(2000)
                continue
            end

            -- 2) baris paling atas dulu, jadi yang menonjol diratakan sebelum lanjut
            local top = open[1].y
            Build.Phase = ("%s y %d, sisa %d block"):format(top < flat and "Ratakan" or "Sapu baris", top, #all)
            if UI.ClearStatus then pcall(function() UI.ClearStatus:SetDesc(Build.Phase .. "\n" .. tostring(Build.Status)) end) end
            if rowNow and rowNow ~= top then
                -- baris selesai: ambil semua drop sebelum pindah
                Build.ClearMaxY = rowNow + 2
                task.wait(0.3)
                Build.clearPickup(live)
                rowNow = nil
                continue
            end
            local row = {}
            for _, v in ipairs(open) do
                if v.y ~= top then break end
                row[#row + 1] = v -- sudah urut kiri -> kanan
            end
            if not rowNow then
                -- 3) lari ke ujung terdekat, arahnya dipegang sampai baris habis
                rowNow = top
                dir = abs(s.x - row[1].x - 0.5) <= abs(s.x - row[#row].x - 0.5) and 1 or -1
                local first = dir > 0 and row[1] or row[#row]
                Build.Status = ("Lari ke ujung %s (%d,%d)"):format(dir > 0 and "kiri" or "kanan", first.x, first.y)
                if not (Build.standable(first.x, top - 1) and walk(first.x, top - 1)) then
                    go(playerState() or s, { first }, false)
                end
                continue
            end
            if dir < 0 then
                for i = 1, #row // 2 do row[i], row[#row + 1 - i] = row[#row + 1 - i], row[i] end
            end

            -- 4) break berurutan dari ujung ke ujung
            local t = row[1]
            Build.CW.Dir = dir
            local below = t.y + 1
            if below < world.h and Build.isLava(fgIdAt(t.x, below)) then
                local lava = { x = t.x, y = below, key = below * world.w + t.x }
                if (fails[lava.key] or 0) < 3 and usable(lava) then hit(lava) continue end
            end
            if usable(t) then hit(t) continue end
            -- anti mondar-mandir: 8x pindah tanpa bisa memukul = tunda dulu
            moves[t.key] = (moves[t.key] or 0) + 1
            if moves[t.key] > 8 then
                fails[t.key], moves[t.key] = 3, 0
                continue
            end
            local back = t.x - dir
            if Build.standable(back, t.y) and walk(back, t.y) and usable(t) then continue end
            if live() and Build.standable(t.x, t.y - 1) and walk(t.x, t.y - 1) and usable(t) then continue end
            if not live() then break end
            s = playerState()
            if not s or not s.grounded then continue end
            if go(s, { t }, false) then continue end
            -- ujungnya belum bisa didatangi: kerjakan yang terjangkau di baris ini
            local other = nil
            for _, v in ipairs(row) do
                if usable(v) then other = v break end
            end
            if other then hit(other) continue end
            if go(s, row, false) then continue end
            -- benar-benar tidak ada jalan: pijakan (maks 2x per tile)
            climbs[t.key] = (climbs[t.key] or 0) + 1
            if climbs[t.key] <= 2 and go(s, { t }, true) then continue end
            fail(t, "belum bisa dijangkau")
        end
        Build.ClearMaxY = nil
        if live() then
            local left = Build.clearScan({})
            local other, names = {}, {}
            for y = 0, world.h - 1 do
                for x = 0, world.w - 1 do
                    local id = fgIdAt(x, y)
                    if id ~= 0 and canBreak(id) and not Build.clearMatch(id, "fg") then
                        local name = itemName(id)
                        if not other[name] then names[#names + 1] = name end
                        other[name] = (other[name] or 0) + 1
                    end
                end
            end
            if #names > 0 then
                for i, name in ipairs(names) do names[i] = name .. " x" .. other[name] end
                notify("Clear World: tidak ikut dipecah", table.concat(names, ", "), 20)
            end
            notify("Clear World", #left == 0 and "Selesai, world bersih"
                or ("Berhenti: %d block tidak terjangkau, mis. (%d,%d)"):format(#left, left[1].x, left[1].y), 15)
        end
        if Build.ClearId == run then
            Build.Clearing = false
            releaseInput()
            autoEnd()
            if UI.ClearToggle then UI.exec(function() UI.ClearToggle:Set(false) end) end
        end
    end)
end

---------------------------------------------------------------------
-- AUTO PUT: isi baris berbentuk Dirt Farm dengan item pilihan dari tas
---------------------------------------------------------------------
function Build.putStop(reason)
    if not Build.Putting then return end
    Build.Putting, Build.AirJump = false, false
    releaseInput()
    autoEnd()
    Build.Phase = reason or "Auto Put dihentikan"
    if UI.PutStatus then pcall(function() UI.PutStatus:SetDesc(Build.Phase) end) end
    if UI.PutToggle then UI.exec(function() UI.PutToggle:Set(false) end) end
    if reason then notify("Auto Put", reason, 8) end
end

function Build.putMark()
    local x, y = Auto.here()
    if not x then return notify("Auto Put", "Kamu belum masuk world", 4) end
    Build.PutPoint = { x = x, y = y, world = Guard.worldName() }
    notify("Auto Put", ("Titik ambil ditandai di (%d,%d). Taruh / drop stok item di sini"):format(x, y), 6)
end

-- Pindah tempat. Platform: lompat naik biasa (tembus dari bawah), turun lewat sisi terdekat (A*).
-- Block padat: pakai cara naik / turun Dirt Farm lewat lorong ujung.
function Build.putMove(x, y, live)
    local function cancel() return not live() end
    local s = playerState()
    if s and s.grounded and floor(s.x) == x and floor(s.y - 0.475) == y then return true end
    local it = ItemDB[Build.PutId]
    if Build.PutId == Build.PLATFORM_ID or (it and it.platform) then
        return walkTo(x, y, 45, cancel)
    end
    return Build.walkRows(x, y, live) or (live() and walkTo(x, y, 30, cancel))
end

-- Stok habis: pergi ke titik ambil dan tunggu sampai item masuk tas
function Build.putRefill(live)
    local id, p = Build.PutId, Build.PutPoint
    if not (p and p.x) then return false, "Item habis dan titik ambil belum ditandai" end
    if p.world ~= Guard.worldName() then return false, "Item habis: titik ambil ada di world lain, tandai ulang" end
    local function cancel() return not live() end
    Build.Phase = "Auto Put: ambil stok"
    Build.Status = ("Menuju titik ambil (%d,%d)"):format(p.x, p.y)
    if not Build.putMove(p.x, p.y, live) then
        if invCount(id) > 0 then return true end
        return false, "Tidak ada jalan ke titik ambil"
    end
    local t0 = os.clock()
    while live() and os.clock() - t0 < 20 do
        if invCount(id) > 0 then
            waitAuto(800) -- beri waktu sisa tumpukan ikut terambil
            return true
        end
        for _, d in ipairs(Drops.snapshot()) do
            if d.id == id and abs(d.x - p.x - 0.5) <= 3 and abs(d.y - p.y - 0.5) <= 2 then
                Move.visitDrop(d, cancel)
                break
            end
        end
        waitAuto(500)
    end
    return invCount(id) > 0, "Stok di titik ambil kosong / tas tidak bisa menerima"
end

-- Tile kosong di baris k (urut kiri -> kanan)
function Build.putEmpty(P, k, skip)
    local y, list, spawn = P.rows[k], {}, Refs.World.spawn
    for _, x in ipairs(P.cols[k]) do
        local key = y * P.W + x
        if fgIdAt(x, y) == 0 and not (spawn and spawn.X == x and spawn.Y == y) and (skip[key] or 0) <= os.clock() then
            list[#list + 1] = { x = x, y = y, key = key }
        end
    end
    return list
end

function Build.putStart()
    Build.abStop("Dihentikan karena Auto Put dimulai")
    if Build.Putting then return end
    local id = Build.PutId
    local err
    if not Refs.World then
        err = "Tekan Hubungkan ke game dulu"
    elseif not OrigIsDown and not AutoInput.bindMenu() then
        err = AutoInput.Error or "Kontrol gerak game belum terhubung"
    elseif not playerState() then
        err = "Kamu belum masuk world"
    elseif not (id and ItemDB[id]) then
        err = "Pilih item Auto Put dulu"
    elseif #landRows() == 0 then
        err = "Tidak ada baris yang muat, cek Bentuk Dirt Farm"
    end
    if err then
        if UI.PutToggle then UI.exec(function() UI.PutToggle:Set(false) end) end
        return notify("Auto Put", err, 5)
    end
    if Build.Running then Build.stop("Dihentikan karena Auto Put dimulai") end
    Build.Clearing = false
    if State.Running then stopFarm("Dihentikan karena Auto Put dimulai") end
    if Clear.Running then stopClear("Dihentikan karena Auto Put dimulai") end
    if Farmer.Running then stopFarmer("Dihentikan karena Auto Put dimulai") end
    if Splice.Running and Splice.stop then Splice.stop("Dihentikan karena Auto Put dimulai") end
    if Pabrik.Running then Pabrik.stop("Dihentikan karena Auto Put dimulai") end

    Build.Putting = true
    Build.PutRun = (Build.PutRun or 0) + 1
    local run, world = Build.PutRun, Refs.World
    local function live() return Build.Putting and Build.PutRun == run and alive() and Refs.World == world end
    table.clear(BadEdge)
    Build.RespawnTried = {}
    autoBegin()
    task.spawn(function()
        local ok, e = pcall(function()
            local skip, tries, sweep = {}, {}, {}
            local function hold(t, why)
                tries[t.key] = (tries[t.key] or 0) + 1
                skip[t.key] = os.clock() + (tries[t.key] >= 4 and 1e9 or 4)
                Build.Status = ("(%d,%d) %s"):format(t.x, t.y, why)
            end
            local function R() return buildReach() - 0.15 end
            local function canPut(t)
                local s = playerState()
                return s ~= nil and s.grounded and stateReaches(s, t.x, t.y, R()) and not overlapsPlayer(t.x, t.y, s)
            end
            -- Berdiri di lorong bawah baris (agak di belakang), lalu pasang ke atas depan.
            local function position(t, dir)
                if canPut(t) then return true end
                for _, c in ipairs({ { t.x - dir, t.y + 1 }, { t.x, t.y + 1 }, { t.x - dir, t.y } }) do
                    if not live() then return false end
                    if Build.standable(c[1], c[2]) and Build.putMove(c[1], c[2], live) and canPut(t) then return true end
                end
                if not live() then return false end
                local spot = Build.spotFor(t.x, t.y, R(), true)
                return spot ~= nil and Build.putMove(spot.x, spot.y, live) and canPut(t)
            end

            while live() do
                task.wait()
                AutoInput.active = true
                -- scan ulang tiap putaran, dari baris paling bawah ke atas
                local P = Build.plan()
                if not P then return Build.putStop("Data baris tidak terbaca") end
                Build.ActivePlan = P
                local list, row, total = nil, nil, 0
                for k = P.K, 1, -1 do
                    local empty = Build.putEmpty(P, k, skip)
                    total += #empty
                    if not list and #empty > 0 then list, row = empty, P.rows[k] end
                end
                Build.Phase = ("Auto Put: sisa %d tile"):format(total)
                if UI.PutStatus then
                    local txt = ("%s\n%s x%d\n%s"):format(Build.Phase, itemName(id), invCount(id), tostring(Build.Status))
                    pcall(function() UI.PutStatus:SetDesc(txt) end)
                end
                if not list then
                    local waiting = false
                    for _, untilAt in pairs(skip) do
                        if untilAt > os.clock() and untilAt < os.clock() + 100 then waiting = true end
                    end
                    if waiting then task.wait(0.5) continue end
                    local left = 0
                    for k = 1, P.K do left += #Build.putEmpty(P, k, {}) end
                    return Build.putStop(left == 0 and "Selesai, semua baris terisi"
                        or ("Selesai, %d tile tidak bisa dipasang"):format(left))
                end
                if invCount(id) <= 0 then
                    local got, why = Build.putRefill(live)
                    if not got and live() then return Build.putStop(why) end
                    continue -- scan lagi, balik ke baris yang tadi
                end
                local s = playerState()
                if not s or s.dead or not s.grounded then task.wait(0.1) continue end

                local first, last = list[1], list[#list]
                local dir = Build.snakeDir(sweep, row, first.x, last.x, s)
                local t = dir > 0 and first or last
                Build.Status = ("Baris y %d %s"):format(row, dir > 0 and "kiri -> kanan" or "kanan -> kiri")
                if not position(t, dir) then
                    if live() then hold(t, "belum bisa dijangkau") end
                elseif not placeOk(t.x, t.y) then
                    hold(t, "tidak boleh dipasang")
                elseif invCount(id) > 0 then
                    sendSetTile("fg", t.x, t.y, id)
                    pcall(function() Refs.Inv:remove(id, 1) end)
                    Build.Placed += 1
                    task.wait(math.max(State.PlaceMs, 140) / 1000)
                    -- ditolak server = terbaca kosong lagi di scan berikutnya
                    tries[t.key] = (tries[t.key] or 0) + 1
                    skip[t.key] = os.clock() + (tries[t.key] >= 4 and 60 or 1.5)
                end
            end
        end)
        if not ok then
            warn("[Xoercy.net] Auto Put error: " .. tostring(e))
            if Build.PutRun == run then Build.putStop("Error: " .. tostring(e)) end
        elseif Build.PutRun == run and Build.Putting then
            Build.putStop("World berubah / sesi berhenti")
        end
    end)
end

function Build.start()
    Build.abStop("Dihentikan karena Dirt Farm dimulai")
    Build.Clearing = false
    if Build.Putting then Build.putStop("Dihentikan karena Bangun Dirt Farm dimulai") end
    if Build.Running then return end
    local err
    if not Build.BlockId then -- belum dipilih: pakai Dirt dari tas
        for _, slot in ipairs(Refs.inventoryEntries()) do
            if string.lower(itemName(slot.id)) == "dirt" then Build.BlockId = slot.id; break end
        end
    end
    local it = Build.BlockId and ItemDB[Build.BlockId]
    if not Refs.World then
        err = "Data world belum ketemu. Tekan 'Hubungkan ke game'"
    elseif not OrigIsDown and not AutoInput.bindMenu() then
        err = AutoInput.Error or "Kontrol gerak game belum terhubung"
    elseif not playerState() then
        err = "Kamu belum masuk world"
    elseif not (it and it.solid) then
        err = "Pilih block padat untuk Dirt Farm"
    elseif #landRows() == 0 then
        err = "Tidak ada baris yang muat (Y atas terlalu bawah). Berdiri di pojok kiri-ATAS Dirt Farm lalu tekan 'Pakai posisi karakter'"
    end
    if err then
        notify("Bangun Dirt Farm", err, 4)
        if UI.BuildToggle then pcall(function() UI.BuildToggle:Set(false) end) end
        return
    end
    if State.Running and not State.Override then stopFarm("Dihentikan karena Bangun Dirt Farm dimulai") end
    if Clear.Running then stopClear("Dihentikan karena Bangun Dirt Farm dimulai") end
    if Farmer.Running then stopFarmer("Dihentikan karena Bangun Dirt Farm dimulai") end
    if Splice.Running and Splice.stop then Splice.stop("Dihentikan karena Bangun Dirt Farm dimulai") end
    if Pabrik.Running then Pabrik.stop("Dihentikan karena Bangun Dirt Farm dimulai") end
    if not Refs.Trees then findTreeRefs() end
    table.clear(Build.Skip)
    table.clear(BuildFail)
    table.clear(Build.FieldSkip)
    table.clear(Build.Row)
    table.clear(Build.Under)
    table.clear(Build.BreakTimes)
    table.clear(Build.LavaSkip)
    table.clear(BadEdge)
    Build.Surface = nil -- dihitung ulang (permukaan tanah asli)
    Build.Reserve = 0
    Build.Route, Build.ActivePlan, Build.NextPunchAt = nil, nil, nil
    Build.LavaCleared = 0
    Build.DropOffUntil, Build.BadDx = 0, nil
    Land.Cache = nil
    Pabrik.BreakFailUntil = 0
    Build.Running = true
    Build.RunId = (Build.RunId or 0) + 1
    Build.Phase = "Menghitung..."
    autoBegin()
    if UI.BuildToggle then pcall(function() UI.BuildToggle:Set(true) end) end
    local id = Build.RunId
    task.spawn(function()
        local ok, e = pcall(Land.Picture and Build.smartLoop or buildLoop, id)
        if not ok then
            warn("[Xoercy.net] Bangun Dirt Farm error: " .. tostring(e))
            if Build.Running then Build.stop("Error: " .. tostring(e)) end
        end
    end)
end

---------------------------------------------------------------------
-- AUTO BREAK: pecah item pilihan di dalam area, tunggu kalau belum ada
---------------------------------------------------------------------
-- Tanpa local baru di luar fungsi (batas register Luau).
function Build.abArea()
    local A, w = Build.AB, Refs.World
    if not w or A.X1 < 0 or A.X2 < 0 or A.World ~= tostring(rawget(w, "name")) then return nil end
    return math.min(A.X1, A.X2), math.min(A.Y1, A.Y2), math.max(A.X1, A.X2), math.max(A.Y1, A.Y2)
end

function Build.abCorner(n, x, y)
    local A, w = Build.AB, Refs.World
    if not w or not x then return notify("Auto Break", "Masuk world dulu", 3) end
    x, y = math.clamp(x, 0, w.w - 1), math.clamp(y, 0, w.h - 1)
    local name = tostring(rawget(w, "name"))
    if n == 1 or A.World ~= name then A.X2, A.Y2 = -1, -1 end
    A.World = name
    if n == 1 then A.X1, A.Y1 = x, y else A.X2, A.Y2 = x, y end
    notify("Auto Break", ("Pojok %d: (%d,%d)"):format(n, x, y), 3)
end

-- Ukuran & posisi kamera game di layar
function Build.abView()
    local v, s = getView(), playerState()
    if not v or not s then return nil end
    return v.ts, v.pv.AbsolutePosition + v.pv.AbsoluteSize / 2, s.x, s.y - 0.475
end

function Build.abCornerHere(n)
    local s = playerState()
    if not s then return notify("Auto Break", "Masuk world dulu", 3) end
    Build.abCorner(n, floor(s.x), floor(s.y - 0.475))
end

-- Ketuk layar 2x: pojok kiri-atas lalu kanan-bawah
function Build.abPickStart()
    if not Build.abView() then
        return notify("Auto Break", "Kamera belum terbaca. Pakai tombol pojok dari posisi karakter", 6)
    end
    Build.abPick = 1
    pcall(function() UI.Window:Close() end)
    notify("Auto Break", "Ketuk tile pojok KIRI-ATAS area", 5)
end

table.insert(Connections, UserInputService.InputBegan:Connect(function(input)
    if not Build.abPick then return end
    local kind = input.UserInputType
    if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
    local ts, center, px, py = Build.abView()
    if not ts then return end
    local n = Build.abPick
    Build.abCorner(n, floor(px + (input.Position.X - center.X) / ts), floor(py + (input.Position.Y - center.Y) / ts))
    if n == 1 then
        Build.abPick = 2
        notify("Auto Break", "Sekarang ketuk tile pojok KANAN-BAWAH", 5)
    else
        Build.abPick = nil
        pcall(function() UI.Window:Open() end)
    end
end))

-- Kotak kuning penanda area di layar (hanya tampilan)
table.insert(Connections, RunService.Heartbeat:Connect(function()
    local x1, y1, x2, y2 = Build.abArea()
    local ts, center, px, py
    if x1 and alive() then ts, center, px, py = Build.abView() end
    if not ts then
        if Build.abGui then Build.abGui.Enabled = false end
        return
    end
    if not Build.abGui then
        pcall(function()
            local gui = Instance.new("ScreenGui")
            gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "XoercyArea", false, 5
            local box = Instance.new("Frame")
            box.Name, box.BackgroundTransparency, box.Active = "Box", 1, false
            local line = Instance.new("UIStroke", box)
            line.Color, line.Thickness = Color3.fromRGB(255, 220, 40), 2
            box.Parent = gui
            gui.Parent = Session.GuiParent(PlayerGui)
            Build.abGui = gui
        end)
        if not Build.abGui then return end
    end
    Build.abGui.Enabled = true
    local box = Build.abGui.Box
    box.Position = UDim2.fromOffset(center.X + (x1 - px) * ts, center.Y + (y1 - py) * ts)
    box.Size = UDim2.fromOffset((x2 - x1 + 1) * ts, (y2 - y1 + 1) * ts)
end))

function Build.abSelected(id)
    for _, want in ipairs(Build.AB.Items) do
        if want == id then return true end
    end
    return false
end

-- Id yang harus dipecah di tile ini (block depan dulu, lalu background)
function Build.abMatch(x, y)
    local id = fgIdAt(x, y)
    if id == 0 then id = tileAt("bg", x, y) or 0 end
    if id ~= 0 and Build.abSelected(id) and canBreak(id) then return id end
    return nil
end

-- Daftar pilihan: item yang ada di area, isi tas, dan pilihan lama
function Build.abLabels()
    local seen, ids = {}, {}
    local function add(id)
        if id and id ~= 0 and not seen[id] and canBreak(id) then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end
    local x1, y1, x2, y2 = Build.abArea()
    if x1 then
        for y = y1, y2 do
            for x = x1, x2 do
                add(fgIdAt(x, y))
                add(tileAt("bg", x, y))
            end
        end
    end
    for _, id in ipairs(placeableIds()) do add(id) end
    for _, id in ipairs(Build.AB.Items) do add(id) end
    local all, picked = {}, {}
    for _, id in ipairs(ids) do
        local label = ("%s [%d]"):format(itemName(id), id)
        all[#all + 1] = label
        if Build.abSelected(id) then picked[#picked + 1] = label end
    end
    return all, picked
end

function Build.abStop(reason)
    if not Build.Breaking then return end
    Build.Breaking = false
    releaseInput()
    autoEnd()
    Build.AB.Status = reason or "Dihentikan"
    if UI.BreakToggle then UI.exec(function() UI.BreakToggle:Set(false) end) end
    if reason then notify("Auto Break", reason, 4) end
end

function Build.abStart()
    if Build.Breaking then return end
    if Build.Running then Build.stop("Dihentikan karena Auto Break dimulai") end
    if Build.Putting then Build.putStop("Dihentikan karena Auto Break dimulai") end
    Build.Clearing = false
    local err
    if not Refs.World or not Refs.Punch then
        err = "Tekan 'Hubungkan ke game' dulu"
    elseif not OrigIsDown and not AutoInput.bindMenu() then
        err = AutoInput.Error or "Kontrol gerak game belum terhubung"
    elseif not Build.abArea() then
        err = "Tandai 2 pojok area di world ini dulu"
    elseif #Build.AB.Items == 0 then
        err = "Pilih minimal 1 item yang mau di-break"
    end
    if err then
        if UI.BreakToggle then UI.exec(function() UI.BreakToggle:Set(false) end) end
        return notify("Auto Break", err, 5)
    end
    local A = Build.AB
    A.Run, A.Broken, Build.Breaking = A.Run + 1, 0, true
    local run, world = A.Run, Refs.World
    local grid = world.fg
    autoBegin()
    task.spawn(function()
        local ok, e = pcall(Build.abLoop, run, world, grid)
        if not ok then
            warn("[Xoercy.net] Auto Break error: " .. tostring(e))
            if A.Run == run then Build.abStop("Error: " .. tostring(e)) end
        end
    end)
end

function Build.abLoop(run, world, grid)
    local A = Build.AB
    local skip, fails = {}, {}
    local function live()
        return Build.Breaking and A.Run == run and alive() and Refs.World == world and world.fg == grid
    end
    -- Pukul 1 tile sampai hancur, jeda dihitung dari awal pukulan
    local function smash(t)
        local id = Build.abMatch(t.x, t.y)
        if not id then return end
        local limit = hitsNeeded(id) * 2 + 6
        A.Status = ("Break %s (%d,%d)"):format(itemName(id), t.x, t.y)
        for _ = 1, limit do
            local s = playerState()
            if not live() or not s or s.dead or not stateReaches(s, t.x, t.y, punchReach() - 0.08) then return end
            if Build.abMatch(t.x, t.y) ~= id then return end
            local t0 = os.clock()
            local r = tryBreak(t.x, t.y, true, true, 0.15, live)
            if r == "broke" then A.Broken = A.Broken + 1 end
            task.wait(math.max(0, A.Ms / 1000 - (os.clock() - t0)))
            if r == "broke" then return end
        end
        skipTile(skip, t.idx, 10) -- ditolak terus: coba lagi nanti
    end
    while live() do
        task.wait()
        local x1, y1, x2, y2 = Build.abArea()
        if not x1 then break end
        local s = playerState()
        if not s or s.dead or not s.grounded then
            releaseInput()
            continue
        end
        local list, now = {}, os.clock()
        for y = y1, y2 do
            for x = x1, x2 do
                local idx = y * world.w + x
                if not skipped(skip, idx, now) and Build.abMatch(x, y) and canWorkAt(x, y) then
                    list[#list + 1] = { x = x, y = y, idx = idx }
                end
            end
        end
        if #list == 0 then
            releaseInput()
            AutoInput.active = false -- diam, boleh digerakkan manual
            A.Status = next(skip) and "Menunggu (ada tile yang dicoba lagi nanti)" or "Menunggu block terisi"
            task.wait(0.1)
            continue
        end
        -- 1) pecahkan yang terjangkau; pijakan kaki paling akhir
        local near, footRow = {}, floor(s.y + 0.01)
        for _, t in ipairs(list) do
            if stateReaches(s, t.x, t.y, punchReach() - 0.08) then
                t.support = t.y == footRow and t.x >= floor(s.x - 0.3) and t.x <= floor(s.x + 0.2999)
                if t.support and not fallAfterBreak(s, t.x, footRow) then
                    skipTile(skip, t.idx, 10) -- di bawahnya berbahaya
                else
                    near[#near + 1] = t
                end
            end
        end
        if #near > 0 then
            table.sort(near, function(a, b)
                if a.support ~= b.support then return not a.support end
                local da = abs(a.x + 0.5 - s.x) + abs(a.y - s.y)
                local db = abs(b.x + 0.5 - s.x) + abs(b.y - s.y)
                return da < db
            end)
            releaseInput()
            smash(near[1])
            continue
        end
        -- 2) cari tempat berdiri / lompat: baris terbawah dulu, lalu terdekat
        table.sort(list, function(a, b)
            if a.y ~= b.y then return a.y > b.y end
            return abs(a.x - s.x) < abs(b.x - s.x)
        end)
        local group = {}
        for i = 1, math.min(8, #list) do group[i] = list[i] end
        AutoInput.active = true
        A.Status = ("Menuju (%d,%d)"):format(group[1].x, group[1].y)
        local sx, sy = startNode(s)
        travelGroup(sx, sy, group, punchReach() - 0.3, false, skip, fails)
    end
    if A.Run == run and Build.Breaking then Build.abStop("World berubah, Auto Break berhenti") end
end

---------------------------------------------------------------------
-- CLEAR WORLD MULTI-TILE + GRID 5x5 + PENANDA TILE
---------------------------------------------------------------------
function Build.cwMarked(dx, dy)
    return table.find(Build.CW.Tiles, dx .. "," .. dy)
end

-- 1 putaran: tile target + tile bertanda di sekitar karakter, maksimal CW.Max
function Build.cwBurst(t, live, R, skip, world)
    local C, s = Build.CW, playerState()
    if not s then return end
    local t0, bx, by = os.clock(), floor(s.x), floor(s.y - 0.475)
    local footRow = floor(s.y + 0.01)
    local list, used = {}, {}
    local function add(x, y)
        if x < 0 or y < 0 or x >= world.w or y >= world.h then return end
        local key = y * world.w + x
        if used[key] or (skip[key] or 0) > os.clock() or not stateReaches(s, x, y, R) then return end
        local layer = fgIdAt(x, y) ~= 0 and "fg" or "bg"
        if not Build.clearMatch(tileAt(layer, x, y), layer) or not canWorkAt(x, y) then return end
        local sp = world.spawn
        if (sp and sp.X == x and sp.Y == y) or Build.stashed(x, y) then return end
        local support = y == footRow and x >= floor(s.x - 0.3) and x <= floor(s.x + 0.2999)
        if support and not fallAfterBreak(s, x, footRow) then return end -- bawahnya berbahaya
        used[key] = true
        list[#list + 1] = { x = x, y = y, key = key, support = support }
    end
    add(t.x, t.y)
    for dy = -2, 2 do
        for dx = -2, 2 do
            if Build.cwMarked(dx, dy) then add(bx + dx * C.Dir, by + dy) end
        end
    end
    table.sort(list, function(a, b)
        if a.support ~= b.support then return not a.support end
        return abs(a.x - bx) + abs(a.y - by) < abs(b.x - bx) + abs(b.y - by)
    end)
    local n = math.min(#list, C.Max)
    for i = 1, n do
        if not live() then return end
        local a = list[i]
        C.Active[a.key] = os.clock() + math.max(0.25, C.Ms / 1000)
        local _, why = tryBreak(a.x, a.y, true, false, nil, live)
        if why == "punch-rejected" then C.Rejected = C.Rejected + 1 end
        if i < n and C.Gap > 0 then task.wait(C.Gap / 1000) end
    end
    task.wait(math.max(0.03, C.Ms / 1000 - (os.clock() - t0)))
end

-- Panel grid 5x5 (bisa digeser)
function Build.cwPanel()
    if Build.cwGui then
        Build.cwGui.Enabled = not Build.cwGui.Enabled
        Build.CW.Show = Build.cwGui.Enabled
        return
    end
    local C = Build.CW
    local dark, text = Color3.fromRGB(16, 21, 34), Color3.fromRGB(232, 238, 249)
    local gray = Color3.fromRGB(36, 45, 68)
    local yellow, green = Color3.fromRGB(250, 204, 21), Color3.fromRGB(34, 197, 94)
    local function make(class, parent, props)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        if class ~= "ScreenGui" and class ~= "UIScale" then
            Instance.new("UICorner", o).CornerRadius = UDim.new(0, 8)
        end
        o.Parent = parent
        return o
    end
    local gui = make("ScreenGui", Session.GuiParent(PlayerGui),
        { Name = "XoercyGrid", ResetOnSpawn = false, DisplayOrder = 1000001 })
    Build.cwGui, C.Show = gui, true
    local frame = make("Frame", gui, { Position = UDim2.new(0, 16, 0, 60), Size = UDim2.fromOffset(216, 392),
        BackgroundColor3 = dark, BackgroundTransparency = 0.05, Active = true })
    local cam = workspace.CurrentCamera
    if cam and cam.ViewportSize.Y < 460 then
        make("UIScale", frame, { Scale = math.max(0.6, (cam.ViewportSize.Y - 70) / 392) })
    end
    local function button(x, y, w, h, label, click)
        local b = make("TextButton", frame, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = gray, TextColor3 = text, Font = Enum.Font.GothamBold, TextSize = 13,
            Text = label, AutoButtonColor = false, BorderSizePixel = 0 })
        if click then b.MouseButton1Click:Connect(click) end
        return b
    end
    local title = make("TextLabel", frame, { Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(160, 24),
        BackgroundTransparency = 1, TextColor3 = text, Font = Enum.Font.GothamBold, TextSize = 13,
        Text = "Clear Grid  (depan →)", TextXAlignment = Enum.TextXAlignment.Left, Active = true })
    button(180, 8, 26, 24, "X", function() gui.Enabled, C.Show = false, false end)

    local cells = {}
    for dy = -2, 2 do
        for dx = -2, 2 do
            local me = dx == 0 and dy == 0
            local b = button(10 + (dx + 2) * 40, 40 + (dy + 2) * 40, 36, 36, me and "☻" or "", not me and function()
                local i = Build.cwMarked(dx, dy)
                if i then table.remove(C.Tiles, i) else table.insert(C.Tiles, dx .. "," .. dy) end
            end or nil)
            if not me then cells[#cells + 1] = { b = b, dx = dx, dy = dy } end
        end
    end

    local rows = {}
    local function stepper(y, label, key, step, min, max, unit)
        local mid = button(48, y, 120, 28, "")
        button(10, y, 34, 28, "−", function() C[key] = math.max(min, C[key] - step) end)
        button(172, y, 34, 28, "+", function() C[key] = math.min(max, C[key] + step) end)
        rows[#rows + 1] = function() mid.Text = label .. " " .. C[key] .. unit end
    end
    stepper(244, "Tile", "Max", 1, 1, 5, "")
    stepper(276, "Jeda", "Ms", 10, 100, 500, " ms")
    stepper(308, "Antar", "Gap", 10, 0, 200, " ms")
    local run = button(10, 344, 140, 38, "START", function()
        if Build.Clearing then Build.Clearing = false else Build.clearStart() end
    end)
    button(154, 344, 52, 38, "Reset", function() table.clear(C.Tiles) end)

    local dragAt, startPos
    title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragAt, startPos = i.Position, frame.Position
        end
    end)
    table.insert(Connections, UserInputService.InputChanged:Connect(function(i)
        if dragAt and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - dragAt
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    table.insert(Connections, UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragAt = nil end
    end))

    -- warna sel realtime
    table.insert(Connections, RunService.Heartbeat:Connect(function(dt)
        if not gui.Enabled then return end
        local s, w, now = playerState(), Refs.World, os.clock()
        for _, c in ipairs(cells) do
            local color = Build.cwMarked(c.dx, c.dy) and yellow or gray
            if s and w and Build.Clearing then
                local x, y = floor(s.x) + c.dx * C.Dir, floor(s.y - 0.475) + c.dy
                if x >= 0 and x < w.w and (C.Active[y * w.w + x] or 0) > now then color = green end
            end
            c.b.BackgroundColor3 = c.b.BackgroundColor3:Lerp(color, math.min(1, dt * 20))
        end
        for _, refresh in ipairs(rows) do refresh() end
        run.Text = Build.Clearing and ("STOP  |  ditolak " .. C.Rejected) or "START"
        run.BackgroundColor3 = Build.Clearing and Color3.fromRGB(200, 60, 60) or Color3.fromRGB(46, 160, 90)
    end))
end

-- Kotak di dunia game: kuning = bertanda, hijau = sedang dipukul
table.insert(Connections, RunService.Heartbeat:Connect(function(dt)
    local C, w = Build.CW, Refs.World
    local ts, center, px, py
    if alive() and w and (C.Show or Build.Clearing) then ts, center, px, py = Build.abView() end
    if not ts then
        if Build.cwOver then Build.cwOver.Enabled = false end
        return
    end
    if not Build.cwOver then
        local gui = Instance.new("ScreenGui")
        gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "XoercyTiles", false, 4
        Build.cwBoxes = {}
        for i = 1, 25 do
            local f = Instance.new("Frame")
            f.BackgroundTransparency, f.BorderSizePixel, f.Visible = 0.75, 0, false
            Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
            local line = Instance.new("UIStroke", f)
            line.Thickness = 2
            f.Parent = gui
            Build.cwBoxes[i] = f
        end
        gui.Parent = Session.GuiParent(PlayerGui)
        Build.cwOver = gui
    end
    Build.cwOver.Enabled = true
    local i, now = 0, os.clock()
    local bx, by = floor(px), floor(py)
    for dy = -2, 2 do
        for dx = -2, 2 do
            i = i + 1
            local f = Build.cwBoxes[i]
            local x, y = bx + dx * C.Dir, by + dy
            local busy = Build.Clearing and x >= 0 and x < w.w and (C.Active[y * w.w + x] or 0) > now
            f.Visible = (busy or Build.cwMarked(dx, dy)) and true or false
            if f.Visible then
                local color = busy and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(250, 204, 21)
                f.BackgroundColor3 = f.BackgroundColor3:Lerp(color, math.min(1, dt * 20))
                f.UIStroke.Color = f.BackgroundColor3
                f.Position = UDim2.fromOffset(center.X + (x - px) * ts + 2, center.Y + (y - py) * ts + 2)
                f.Size = UDim2.fromOffset(ts - 4, ts - 4)
            end
        end
    end
end))

Auto.landInfo = landInfo
Auto.landRows = landRows
Auto.seedOfBlock = seedOfBlock
Auto.blockOfSeed = blockOfSeed
Auto.parseDropTarget = parseDropTarget

Auto.walkTo = walkTo
Auto.startSpliceRoam = startSpliceRoam
Auto.stopSpliceRoam = stopSpliceRoam
Auto.treeReadyAt = treeReadyAt
Auto.plantSpotOk = plantSpotOk
Auto.stopWalk = function() Move.Homing = false end
Auto.here = function()
    local s = playerState()
    if s then return startNode(s) end
    return nil
end
Auto.startClear = startClear
Auto.startFarmer = startFarmer
Auto.updateClearStatus = updateClearStatus
Auto.updateFarmerStatus = updateFarmerStatus
Auto.findTreeRefs = findTreeRefs
Auto.tileOpen = openAt
Auto.releaseInput = releaseInput
Auto.BadEdge = BadEdge
Auto.ClearFail = ClearFail
Auto.resetReach = function() Reach = nil end
end)() end -- do (gerak otomatis)

---------------------------------------------------------------------
-- ANTI AFK
---------------------------------------------------------------------
table.insert(Connections, LocalPlayer.Idled:Connect(function()
    if State.AntiAfk and alive() then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end))

---------------------------------------------------------------------
-- UI WINDUI
---------------------------------------------------------------------
-- Bahasa tersimpan dipakai langsung. Pilihan bahasa tidak menahan pembuatan menu.
Session.Report("Membuat menu Xoercy.net")
pcall(function()
    local c = Color3.fromHex
    WindUI:AddTheme({
        Name = "Xoercy",
        Accent = c("#1A2338"), Dialog = c("#151C2D"), Outline = c("#7DD3FC"),
        Text = c("#E8EEF9"), Placeholder = c("#8492AD"), Background = c("#0F1422"),
        Button = c("#2A3858"), Icon = c("#7DD3FC"),
    })
end)
Session.WindowSize = (function()
    local camera = workspace.CurrentCamera
    local view = camera and camera.ViewportSize or Vector2.new(1280, 720)
    return Vector2.new(math.clamp(view.X - 60, 480, 700), math.clamp(view.Y - 60, 300, 440))
end)()
local Window = I18N.wrap(WindUI:CreateWindow({
    Title = "Xoercy.net",
    Icon = "sprout",
    Author = "v5.9.27 | Main",
    Folder = "KzoyzOpus",
    Size = UDim2.fromOffset(Session.WindowSize.X, Session.WindowSize.Y),
    MinSize = Vector2.new(480, 300),
    Theme = "Dark",
    Resizable = true,
    HideSearchBar = false,  -- kolom cari fitur
    Transparent = true,
    SideBarWidth = Session.WindowSize.X < 580 and 150 or 175,
    ToggleKey = Enum.KeyCode.Insert,  -- PC: tekan Insert untuk buka/tutup menu
}))
assert(Window, "WindUI tidak mengembalikan jendela menu")
UI.Window = Window
pcall(function() WindUI:SetTheme("Xoercy") end)
Session.MenuCreated = true
Session.StartupWindow = Window
pcall(function() if type(Window.Open) == "function" then Window:Open() end end)
pcall(function()
    Window:OnOpen(function()
        if alive() and UI.InvDirty then
            UI.later("inv-open", function() refreshInvDropdown(false) end, 0.15)
        end
    end)
end)
Session.Report("Menu dibuat; menyiapkan tab")
-- Tombol minimize muncul di mobile DAN PC (OnlyMobile=false), bisa digeser.
-- Cadangan PC: kalau tombol susah dicari, tekan Insert.
pcall(function()
    Window:EditOpenButton({
        Title = "Xoercy.net",
        Icon = "sprout",
        Draggable = true,
        OnlyMobile = false,
    })
end)

-- Kalau 1 elemen error, tab lain tetap dibuat
local function safe(fn)
    local ok, err = pcall(fn)
    if not ok then warn("[Xoercy.net] UI error: " .. tostring(err)) end
end

-- Tiap fitur punya tab sendiri
-- Kalau 1 elemen error, elemen lain tetap dibuat
local function safe(fn)
    local ok, err = pcall(fn)
    if not ok then warn("[Xoercy.net] UI error: " .. tostring(err)) end
end

local function makeTab(title, icon)
    local ok, t = pcall(function() return Window:Tab({ Title = title, Icon = icon }) end)
    if not ok or not t then t = Window:Tab({ Title = title }) end
    UI.Tabs[title] = t
    return t
end

-- Kotak di dalam tab yang bisa dibuka / ditutup (supaya tab tidak terlihat penuh).
-- WindUI lama tanpa fitur ini: cuma judul, elemen tetap di tab.
local function box(tab, title, opened)
    local ok, sec = pcall(function()
        return tab:Section({ Title = title, Box = true, BoxBorder = true, Opened = opened == true })
    end)
    if ok and type(sec) == "table" and type(sec.Toggle) == "function" then return sec end
    pcall(function() tab:Section({ Title = title }) end)
    return tab
end
local Box = {}

-- Angka pakai Slider; kalau gagal, pakai kotak input
local function addNumber(tab, o)
    local ok = pcall(function()
        tab:Slider({
            Title = o.Title,
            Desc = o.Desc,
            Step = o.Step or 1,
            Value = { Min = o.Min, Max = o.Max, Default = o.Default },
            Callback = function(v)
                v = tonumber(v)
                if v then o.Callback(v) end
            end,
        })
    end)
    if ok then return end
    safe(function()
        tab:Input({
            Title = o.Title,
            Desc = (o.Desc and (o.Desc .. " ") or "") .. "(" .. o.Min .. "-" .. o.Max .. ")",
            Value = tostring(o.Default),
            Placeholder = tostring(o.Default),
            Callback = function(text)
                local v = tonumber(text)
                if v then o.Callback(math.clamp(v, o.Min, o.Max)) end
            end,
        })
    end)
end

---------------------------------------------------------------------
-- KELUAR / MASUK WORLD (dipakai auto drop Dirt Farm)
---------------------------------------------------------------------
do (function()
    local function worldName()
        local n = Refs.World and rawget(Refs.World, "name")
        return type(n) == "string" and n or ""
    end
    local function strip(s) return (tostring(s or ""):gsub("`.", "")) end

    local function leaveWorld()
        local m = Refs.Menu
        if m and type(rawget(m, "openPicker")) == "function" and pcall(m.openPicker) then
            return true
        end
        local w = Refs.World
        if w and type(rawget(w, "call")) == "function" then
            return (pcall(w.call, "LeaveWorld"))
        end
        return false
    end

    -- Masuk world lewat menu game (sama seperti ketik nama world lalu Enter)
    local function enterWorld(name, live)
        if live and not live() then return false, "Perjalanan dibatalkan" end
        local w = Refs.World
        if not w or name == "" then return false, "nama world tidak diketahui" end
        local oldFg = rawget(w, "fg")
        local m = Refs.Menu
        if m and type(rawget(m, "enter")) == "function" then
            local ok, err = pcall(m.enter, name)
            if live and not ok then return false, tostring(err) end
        elseif type(rawget(w, "enter")) == "function" then
            local ok, res, msg = pcall(w.enter, name)
            if ok and not res then return false, strip(msg) end
        else
            return false, "fungsi masuk world tidak ketemu"
        end
        -- berhasil kalau data world sudah diganti yang baru
        local t0 = os.clock()
        while alive() and os.clock() - t0 < 8 do
            if live and not live() then return false, "Perjalanan dibatalkan" end
            local current = Refs.World
            if live and current and current ~= w and rawget(current, "name") == name
                and type(rawget(current, "fg")) == "table" then return true end
            if rawget(w, "fg") ~= oldFg then return true end
            task.wait(0.25)
        end
        return false, "world penuh / dikunci / gagal"
    end

    Guard.worldName, Guard.leaveWorld, Guard.enterWorld = worldName, leaveWorld, enterWorld
    function Guard.afterEnter()
        Auto.resetReach()
        pcall(findDropRefs)
        pcall(Auto.findTreeRefs)
        table.clear(DropFailUntil)
    end
end)() end

local function reconnect(show)
    local function step(n, text)
        Session.Task = { text = text, progress = n / 4, at = os.clock() }
        task.wait() -- beri 1 frame supaya status tampil sebelum proses berat
    end
    step(1, "Membaca isi tas")
    Auto.resetReach()
    if pcall(Anim.quickRefs) and Refs.Inv then
        UI.checkInventory(true, true)
        task.wait()
    end
    step(2, "Memindai data game")
    findRefs()
    AutoInput.bindMenu()
    watchInventory()
    UI.checkInventory(true, true)
    step(3, "Mencari drop dan pohon")
    findDropRefs(true)
    Drops.LastError = nil
    Auto.findTreeRefs()
    table.clear(DropFailUntil)
    step(4, "Menyiapkan animasi")
    Anim.fn, Anim.idx = nil, nil
    pcall(Anim.findFast)
    if State.LiteMode then setLite(true) end
    Session.Task = nil
    if show then notify(show, refsText(), 5) end
end

---------------------------------------------------------------------
-- TAB: DIRT FARM
---------------------------------------------------------------------
do (function()
    local BTab = makeTab("Auto Break", "hammer")
    local LTab = makeTab("Dirt Farm", "layout-grid")
    local STab = makeTab("Bentuk Farm", "ruler")
    local CTab = makeTab("Clear World", "eraser")
    local PTab = makeTab("Auto Put", "package")
    local GTab = makeTab("Pengaturan", "settings")

    -- ===== Auto Break =====
    safe(function()
        UI.BreakStatus = BTab:Paragraph({ Title = "Status Auto Break", Desc = "-" })
    end)
    safe(function()
        local c = box(BTab, "1. Area", true)
        c:Button({ Title = "Tandai area (ketuk layar 2x)", Desc = "Pojok kiri-atas, lalu kanan-bawah",
            Callback = function() Build.abPickStart() end })
        c:Button({ Title = "Pojok 1 = posisi karakter", Callback = function() Build.abCornerHere(1) end })
        c:Button({ Title = "Pojok 2 = posisi karakter", Callback = function() Build.abCornerHere(2) end })
    end)
    safe(function()
        local c = box(BTab, "2. Item", true)
        local dd = c:Dropdown({
            Title = "Item yang di-break", Desc = "Bisa pilih lebih dari satu",
            Values = {}, Value = {}, Multi = true, AllowNone = true,
            Callback = function(opts)
                local ids = {}
                for _, o in pairs(type(opts) == "table" and opts or { opts }) do
                    local text = type(o) == "table" and o.Title or o
                    local id = tonumber(string.match(tostring(text), "%[(%d+)%]$"))
                    if id then ids[#ids + 1] = id end
                end
                Build.AB.Items = ids
            end,
        })
        c:Button({ Title = "Muat daftar item", Desc = "Baca item di area + isi tas",
            Callback = function()
                UI.later("ab-items", function()
                    local all, picked = Build.abLabels()
                    dd:Refresh(all)
                    if #picked > 0 then dd:Select(picked) end
                    notify("Auto Break", #all .. " item terbaca", 3)
                end)
            end })
    end)
    safe(function()
        local c = box(BTab, "3. Jalankan", true)
        UI.BreakToggle = c:Toggle({
            Title = "Auto Break", Desc = "Tunggu kalau kosong, langsung pukul kalau terisi", Value = false,
            Callback = function(on)
                if on then Build.abStart() else Build.abStop() end
            end,
        })
        addNumber(c, {
            Title = "Jeda pukul (ms)", Desc = "Kecil = cepat. Kalau sering ditolak, naikkan",
            Min = 185, Max = 400, Step = 5, Default = math.clamp(Build.AB.Ms, 185, 400),
            Callback = function(v) Build.AB.Ms = math.floor(v) end,
        })
    end)
    task.spawn(function()
        local shown
        while alive() do
            local A = Build.AB
            local x1, y1, x2, y2 = Build.abArea()
            local txt = ("Status : %s\nArea   : %s\nItem   : %d dipilih\nHancur : %d\nAksi   : %s"):format(
                Build.Breaking and "JALAN" or "BERHENTI",
                x1 and ("(%d,%d) - (%d,%d)"):format(x1, y1, x2, y2) or "belum ditandai",
                #A.Items, A.Broken, A.Status)
            if UI.BreakStatus and txt ~= shown and UI.visible("Auto Break") then
                shown = txt
                pcall(function() UI.BreakStatus:SetDesc(txt) end)
            end
            task.wait(0.5)
        end
    end)

    -- ===== Dirt Farm =====
    safe(function()
        UI.LahanStatus = LTab:Paragraph({ Title = "Status Dirt Farm", Desc = "-" })
    end)

    local lCtl = box(LTab, "Bangun Dirt Farm", true)
    local gCtl = box(GTab, "Umum", true)
    local lShape = box(STab, "Bentuk Dirt Farm", true)

    safe(function()
        UI.BuildToggle = lCtl:Toggle({
            Title = "Bangun Dirt Farm",
            Desc = "Gali per baris tanpa kembali ke awal, pukulan lebih rapat, lava terjangkau didahulukan. Block kurang: produksi 1 baris",
            Value = false,
            Callback = function(on)
                if on then Build.start() elseif Build.Running then Build.stop() end
            end,
        })
    end)

    safe(function()
        gCtl:Button({
            Title = "Hubungkan ke game",
            Desc = "Pakai setelah pindah world",
            Callback = function() UI.later("reconnect", function() reconnect("Koneksi") end) end,
        })
    end)
    addNumber(gCtl, {
        Title = "Jeda pasang (ms)", Desc = "Kecil = cepat. Banyak yang bolong = naikkan",
        Min = 140, Max = 600, Step = 10, Default = math.clamp(State.PlaceMs, 140, 600),
        Callback = function(v) State.PlaceMs = math.floor(v) end,
    })
    safe(function()
        gCtl:Toggle({
            Title = "Mode hemat (tanpa efek & suara)",
            Desc = "Untuk HP yang berat / patah-patah",
            Value = State.LiteMode,
            Callback = function(on) State.LiteMode = on; setLite(on) end,
        })
    end)

    safe(function()
        UI.RecordToggle = gCtl:Toggle({
            Title = "Rekam gerakan (maks 40 detik)",
            Desc = "Nyalakan, naik manual, lalu matikan. Hasilnya otomatis disalin",
            Value = false,
            Callback = function(on) Build.record(on) end,
        })
    end)

    safe(function()
        UI.BuildBlockDropdown = lCtl:Dropdown({
            Title = "Block Dirt Farm",
            Desc = "Block padat dari inventori",
            Values = { "(memuat...)" },
            Callback = function(opt)
                local id = tonumber(string.match(opt or "", "%[(%d+)%]$"))
                if id then Build.BlockId = id end
            end,
        })
    end)

    safe(function()
        lShape:Toggle({
            Title = "Bentuk otomatis (sesuai gambar)",
            Desc = "Selebar world, ujung kiri & kanan kosong. Matikan untuk tangga manual cara lama",
            Value = Land.Picture,
            Callback = function(on)
                if Build.Running and on ~= Land.Picture then Build.stop("Dihentikan: bentuk Dirt Farm diganti") end
                Land.Picture, Land.Cache = on, nil
            end,
        })
    end)
    addNumber(lShape, {
        Title = "Kolom kosong di tiap ujung", Desc = "Untuk bentuk otomatis",
        Min = 1, Max = 4, Step = 1, Default = Land.Margin,
        Callback = function(v) Land.Margin, Land.Cache = math.floor(v), nil end,
    })
    safe(function()
        lCtl:Toggle({
            Title = "Cari seed otomatis",
            Desc = "Kalau tidak ada seed & pohon: sisakan 10 block, pasang-pecah sampai dapat seed",
            Value = Build.FindSeed,
            Callback = function(on) Build.FindSeed = on end,
        })
    end)

    local function num(text, def)
        local v = tonumber(tostring(text or ""):match("%-?%d+"))
        return v or def
    end

    safe(function()
        lShape:Input({
            Title = "X awal",
            Desc = "Kolom paling kiri",
            Value = tostring(Land.X0),
            Placeholder = "0",
            Callback = function(t) Land.X0 = math.max(0, num(t, Land.X0)) end,
        })
    end)

    safe(function()
        lShape:Input({
            Title = "X akhir",
            Desc = "Kolom paling kanan (lebih dari lebar world = sampai ujung)",
            Value = tostring(Land.X1),
            Placeholder = "99",
            Callback = function(t) Land.X1 = math.max(0, num(t, Land.X1)) end,
        })
    end)

    safe(function()
        lShape:Input({
            Title = "Y baris atas",
            Desc = "Baris block paling atas. Baris di bawahnya otomatis sampai di atas bedrock (tanah digali)",
            Value = tostring(Land.Y0),
            Placeholder = "2",
            Callback = function(t) Land.Y0 = math.max(1, num(t, Land.Y0)) end,
        })
    end)

    safe(function()
        lShape:Button({
            Title = "Pakai posisi karakter sebagai pojok kiri-atas",
            Desc = "Berdiri di atas block pertama baris paling atas, lalu tekan (tangga kiri di sebelah kirinya)",
            Callback = function()
                local x, y = Auto.here()
                if not x then
                    notify("Dirt Farm", "Kamu belum masuk world", 3)
                    return
                end
                -- block yang dipijak = block pertama baris atas, kolom tangga kiri di sebelah kirinya
                Land.X0, Land.Y0 = math.max(0, x - 1), y + 1
                notify("Dirt Farm", ("X awal %d, Y baris atas %d"):format(Land.X0, Land.Y0), 4)
            end,
        })
    end)




    safe(function()
        local c = box(CTab, "Clear World", true)
        UI.ClearStatus = c:Paragraph({ Title = "Sisa block", Desc = "-" })
        c:Button({ Title = "Buka / tutup Grid 5x5", Desc = "Pilih tile, jumlah, dan kecepatan",
            Callback = function() Build.cwPanel() end })
        UI.ClearToggle = c:Toggle({
            Title = "Clear World",
            Desc = "Per baris zig-zag, memukul beberapa tile sesuai Grid",
            Value = false,
            Callback = function(on)
                if on then Build.clearStart() else Build.Clearing = false end
            end,
        })
    end)

    safe(function()
        local c = box(PTab, "Auto Put", true)
        UI.PutStatus = c:Paragraph({ Title = "Status Auto Put", Desc = "-" })
        UI.PutDropdown = c:Dropdown({
            Title = "Item Auto Put",
            Desc = "Dari backpack. Matikan Auto Put dulu kalau mau ganti",
            Values = { "(memuat...)" },
            Callback = function(opt)
                local id = tonumber(string.match(opt or "", "%[(%d+)%]$"))
                if id and not Build.Putting then Build.PutId = id end
            end,
        })
        c:Button({
            Title = "Tandai titik ambil (posisi karakter)",
            Desc = "Berdiri di tempat stok item, lalu tekan",
            Callback = function() Build.putMark() end,
        })
        UI.PutToggle = c:Toggle({
            Title = "Auto Put",
            Desc = "Isi baris sesuai Bentuk Dirt Farm, dari bawah ke atas",
            Value = false,
            Callback = function(on)
                if on then Build.putStart() else Build.putStop() end
            end,
        })
        UI.LastPutSig = nil
    end)

    pcall(function() BTab:Select() end)

    -- Panel kecil di layar: timer + kegiatan sekarang, plus notifikasi tiap ganti kegiatan
    task.spawn(function()
        local gui, label, run, startAt, elapsed, last, lastAt = nil, nil, nil, 0, 0, nil, 0
        while alive() do
            local active = Build.Running or Build.Clearing or Build.Putting
            local id = Build.Running and ("f" .. tostring(Build.RunId))
                or Build.Putting and ("p" .. tostring(Build.PutRun)) or ("c" .. tostring(Build.ClearId))
            if active and run ~= id then
                run, startAt, last = id, os.clock(), nil
            end
            if run then
                if active then elapsed = math.floor(os.clock() - startAt) end
                if not gui then
                    pcall(function()
                        gui = Instance.new("ScreenGui")
                        gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "XoercyTimer", false, 1000000
                        label = Instance.new("TextLabel")
                        label.AnchorPoint = Vector2.new(0.5, 0)
                        label.Position, label.Size = UDim2.new(0.5, 0, 0, 8), UDim2.new(0, 330, 0, 62)
                        label.BackgroundColor3, label.BackgroundTransparency = Color3.fromRGB(16, 21, 34), 0.2
                        label.TextColor3 = Color3.fromRGB(232, 238, 249)
                        label.Font, label.TextSize, label.TextWrapped = Enum.Font.GothamMedium, 13, true
                        label.Parent = gui
                        Instance.new("UICorner", label).CornerRadius = UDim.new(0, 10)
                        gui.Parent = Session.GuiParent(PlayerGui)
                    end)
                end
                if label then
                    label.Text = ("%s  %02d:%02d:%02d\n%s\n%s"):format(active and "JALAN" or "BERHENTI",
                        elapsed // 3600, elapsed // 60 % 60, elapsed % 60, tostring(Build.Phase), tostring(Build.Status))
                end
                local kind = tostring(Build.Phase):match("^[^:%(%d]+")
                if active and kind and kind ~= last and os.clock() - lastAt >= 3 then
                    last, lastAt = kind, os.clock()
                    notify("Sedang: " .. kind, tostring(Build.Phase), 3)
                end
            end
            task.wait(0.5)
        end
        if gui then gui:Destroy() end
    end)

    task.spawn(function()
        while alive() do
            if UI.visible("Dirt Farm") then
                local txt
                if Refs.World then
                    local info = Build.Info
                    if not (Build.Running and info) then
                        local key = tostring(Build.BlockId) .. "|" .. Land.X0 .. "|" .. Land.X1 .. "|" .. Land.Y0
                        if not info or not Build.InfoAt or os.clock() - Build.InfoAt > 5 or Build.InfoKey ~= key
                            or Build.InfoWorld ~= Refs.World or Build.InfoGrid ~= Refs.World.fg then
                            info = Auto.landInfo(Build.BlockId)
                            Build.Info, Build.InfoAt, Build.InfoKey = info, os.clock(), key
                            Build.InfoWorld, Build.InfoGrid = Refs.World, Refs.World.fg
                        end
                    end
                    local rows = Auto.landRows()
                    local have = Build.BlockId and invCount(Build.BlockId) or 0
                    local seed = Auto.seedOfBlock(Build.BlockId)
                    txt = table.concat({
                        "Status   : " .. (Build.Running and "JALAN" or "BERHENTI") .. " - " .. Build.Phase,
                        (#rows > 0) and ("Bentuk   : %d baris (y %d-%d), x %d-%d, %s"):format(
                            #rows, rows[1], rows[#rows], math.min(Land.X0, Land.X1), math.max(Land.X0, Land.X1),
                            Land.Picture and ("ujung kosong " .. Land.Margin .. " kolom") or "tangga kiri & kanan")
                            or "Bentuk   : tidak ada baris yang muat (Y atas terlalu bawah)",
                        ("Block    : %s | punya %d | butuh %d%s"):format(Build.BlockId and itemName(Build.BlockId) or "-",
                            have, info.need, (info.need > have) and (" (kurang " .. (info.need - have) .. ")") or " (cukup)"),
                        ("Terpasang: %d / %d%s"):format(info.done, info.total,
                            info.blocked > 0 and (" | terhalang block lain: " .. info.blocked) or ""),
                        (info.carve > 0) and ("Gali     : sisa " .. info.carve .. " tile (celah, tangga, background)")
                            or "Gali     : selesai",
                        "Seed block: " .. (seed and (itemName(seed) .. " x" .. invCount(seed)) or "-"),
                        ("Produksi : panen %d | tanam %d"):format(Build.Harvested, Build.Planted),
                        "Aksi     : " .. Build.Status,
                        ("Lava     : prioritas otomatis | dibersihkan %d | jeda pukul %d ms"):format(
                            Build.LavaCleared or 0, Build.PunchMs or 200),
                    }, "\n")
                else
                    txt = "Data world belum ketemu"
                end
                if UI.LahanStatus and txt ~= Build.Shown then
                    Build.Shown = txt
                    pcall(function() UI.LahanStatus:SetDesc(txt) end)
                end
            end
            task.wait(1.5)
        end
    end)
end)() end

---------------------------------------------------------------------
-- INIT
---------------------------------------------------------------------
-- Thread pekerjaan UI: callback tombol di sebagian executor tidak punya izin mengubah dropdown.
task.spawn(function()
    while alive() do
        if UI.InvDirty and not UI.InvBusy and not invRefreshPending and UI.menuOpen() then
            refreshInvDropdown(false)
        end
        local ok, err = pcall(UI.runJobs)
        if not ok then warn("[Xoercy.net] UI runner: " .. tostring(err)) end
        task.wait(0.15)
    end
end)

task.spawn(function()
    reconnect("Xoercy.net v5.9.27 Dirt Farm")
    Config.start()
end)

---------------------------------------------------------------------
-- CLEANUP (otomatis saat script dijalankan ulang)
---------------------------------------------------------------------
Session.Cleanup = function()
    if Session.Closed then return end
    Session.Closed = true
    table.clear(UI.Jobs)
    Session.CloseBoot()
    State.Running = false
    if Config.AutoSave then pcall(Config.save, false) end -- simpan sebelum ditutup
    Build.Running, Build.AirJump, Pabrik.Running = false, false, false
    Build.Clearing, Build.Putting, Build.Breaking, Build.abPick = false, false, false, nil
    for _, key in ipairs({ "abGui", "cwGui", "cwOver" }) do
        if Build[key] then pcall(function() Build[key]:Destroy() end) end
    end
    State.Override = nil
    pcall(Auto.stopWalk)
    AutoInput.active = false
    pcall(Auto.releaseInput)
    if Build.Rec then pcall(Build.record, false) end
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Connections)
    pcall(setLite, false)
    pcall(unhookJammer)
    AutoInput.unbindMenu()
    if Shared.EmptyRemotes then pcall(function() Shared.EmptyRemotes:Destroy() end) end
    if not Session.WindowDestroying then pcall(function() Window:Destroy() end) end
end

pcall(function()
    Window:OnDestroy(function()
        -- WindUI sudah menangani penghancuran jendelanya sendiri.
        Session.WindowDestroying = true
        if not Session.Closed then Session.Cleanup() end
    end)
end)

Session.Ready = true
Session.CloseBoot()
end, function(message)
    if debug and type(debug.traceback) == "function" then return debug.traceback(tostring(message), 2) end
    return tostring(message)
end)
if not startupOk then Session.FailStartup(startupError) end
