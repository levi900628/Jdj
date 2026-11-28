-- ==========================================
-- Grow a Garden 1 - Auto Hop & ESP (Remake)
-- Fitur: Auto Event, ESP, Auto Hop jika ketemu Pet > 2KG
-- ==========================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- KONFIGURASI
local CONFIG = {
    MinWeight = 2.0,      -- Berat minimum untuk hop (2 KG)
    CheckInterval = 2,    -- Interval cek setiap 2 detik
    ESPColor = Color3.fromRGB(255, 0, 0), -- Warna ESP (Merah)
    PlaceID = 126884695634066   -- GANTI DENGAN PLACE ID GAME "GROW A GARDEN 1"
}

-- Variabel
local eggESPObjects = {}

-- ==========================================
-- 1. EGG ESP FUNCTION
-- ==========================================
function createEggESP(part)
    if not part:IsA("BasePart") then return end
    
    local esp = Instance.new("Highlight", part)
    esp.FillColor = CONFIG.ESPColor
    esp.FillTransparency = 0.5
    esp.OutlineColor = CONFIG.ESPColor
    esp.OutlineTransparency = 0
    esp.Parent = part
    
    table.insert(eggESPObjects, esp)
end

-- Setup awal ESP
for _, part in ipairs(workspace:GetChildren()) do
    if part.Name:lower():find("egg") or part.Name:lower():find("pet") then
        createEggESP(part)
    end
end

-- Tambahkan ESP saat objek baru masuk ke workspace
workspace.ChildAdded:Connect(function(child)
    if child.Name:lower():find("egg") or child.Name:lower():find("pet") then
        createEggESP(child)
    end
end)

-- ==========================================
-- 2. AUTOMATIC EVENT
-- ==========================================
function autoEvent()
    local gui = player.PlayerGui:FindFirstChild("GUI") or player.PlayerGui:FindFirstChild("UI")
    if gui then
        local btn = gui:FindFirstChild("EventButton") or gui:FindFirstChild("ActivateEvent") or gui:FindFirstChild("StartEvent")
        if btn and btn.Enabled then
            btn.MouseButton1Click:Fire()
            print("[Auto] Event Clicked!")
        end
    end
    
    -- Fallback: Coba remote event umum
    local remote = ReplicatedStorage:FindFirstChild("TriggerEvent") or ReplicatedStorage:FindFirstChild("StartEvent")
    if remote then
        remote:FireServer()
    end
end

-- Jalankan event setiap 10 detik
while true do
    wait(10)
    autoEvent()
end

-- ==========================================
-- 3. AUTO SERVER HOP (CARI PET > 2KG)
-- ==========================================
function checkAndHop()
    local foundHuge = false
    local foundPet = nil

    -- Loop semua anak di workspace
    for _, obj in ipairs(workspace:GetChildren()) do
        -- Cek apakah ini bagian dari telur atau pet
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local nameLower = obj.Name:lower()
            
            -- Cari properti berat. Nama properti bisa berbeda tergantung update game.
            -- Kita coba beberapa kemungkinan nama properti berat.
            local weight = obj:GetAttribute("Weight") 
                        or obj:GetAttribute("Kg") 
                        or obj:GetAttribute("Mass")
                        or obj:GetAttribute("Size") -- Kadang size digunakan sebagai proxy berat
            
            if weight and type(weight) == "number" then
                if weight >= CONFIG.MinWeight then
                    foundHuge = true
                    foundPet = obj
                    break -- Stop search karena sudah ditemukan
                end
            end
            
            -- Jika tidak ada atribut berat, kita asumsikan semua telur/pet yang terlihat adalah kandidat
            -- (Ini fallback jika game tidak menyimpan data berat di atribut)
            if not weight and (nameLower:find("egg") or nameLower:find("pet")) then
                -- Asumsi: Jika tidak ada data berat, kita anggap aman untuk hop? 
                -- Atau kita skip sampai ada data jelas. Di sini kita skip dulu.
            end
        end
    end

    if foundHuge then
        print("[Hop] Found HUGE PET (> " .. CONFIG.MinWeight .. "kg)! Hoping...")
        -- Lakukan Server Hop
        TeleportService:TeleportToPlaceInstance(CONFIG.PlaceID, game.JobId, player)
    else
        -- print("[Hop] No huge pets found yet. Waiting...")
    end
end

-- Loop utama pengecekan berat
while true do
    wait(CONFIG.CheckInterval)
    checkAndHop()
end
