-- ==========================================
-- Grow a Garden 1 - Advanced Auto Hop & ESP
-- Place ID: 126884695634066
-- ==========================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- KONFIGURASI UTAMA
local CONFIG = {
    MinWeight = 2.0,      -- Berat minimum (KG) untuk hop
    CheckInterval = 3,    -- Cek setiap 3 detik
    PlaceID = 126884695634066, -- Place ID Game
    ESPColor = Color3.fromRGB(0, 255, 255), -- Warna ESP (Cyan/Biru Muda agar kontras)
}

-- VARIABEL STATUS
local isRunning = true
local lastHopTime = 0
local cooldownHop = 5 -- Delay antar hop (detik) agar tidak spam

-- ==========================================
-- 1. UI HUD SEDERHANA
-- ==========================================
local function createHUD()
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 200, 0, 40)
    frame.Position = UDim2.new(0.5, -100, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    frame.BorderSizePixel = 2
    frame.BorderColor3 = Color3.fromRGB(255, 255, 255)
    frame.Parent = player.PlayerGui:FindFirstChild("CoreGui") or player.PlayerGui
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "Grow a Garden Auto-Hop"
    label.Font = Enum.Font.GothinBold
    label.TextSize = 14
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Parent = frame
    
    return frame
end

local hudFrame = createHUD()
local hudLabel = hudFrame:FindFirstChild("TextLabel") or hudFrame:FindFirstChild("TextButton") -- Fallback jika nama beda

local function updateHUD(text)
    if hudLabel then
        hudLabel.Text = text
    end
    print("[HUD] " .. text)
end

-- ==========================================
-- 2. EGG ESP FUNCTION
-- ==========================================
local eggESPObjects = {}

function createEggESP(part)
    if not part:IsA("BasePart") then return end
    
    -- Cek apakah sudah ada ESP
    for _, esp in ipairs(eggESPObjects) do
        if esp.Parent == part then return end
    end

    local esp = Instance.new("Highlight", part)
    esp.FillColor = CONFIG.ESPColor
    esp.FillTransparency = 0.6
    esp.OutlineColor = CONFIG.ESPColor
    esp.OutlineTransparency = 0.2
    esp.Parent = part
    
    table.insert(eggESPObjects, esp)
end

-- Setup awal
for _, part in ipairs(workspace:GetChildren()) do
    if part.Name:lower():find("egg") or part.Name:lower():find("pet") or part.Name:lower():find("plant") then
        createEggESP(part)
    end
end

workspace.ChildAdded:Connect(function(child)
    if child.Name:lower():find("egg") or child.Name:lower():find("pet") or child.Name:lower():find("plant") then
        createEggESP(child)
    end
end)

-- ==========================================
-- 3. LOGIKA PENCARIAN PET BERAT
-- ==========================================
function findHeavyPet()
    updateHUD("Mencari Pet > " .. CONFIG.MinWeight .. " KG...")
    
    local foundPet = nil
    local weightFound = 0

    -- 1. Coba cari dari Workspace (Objek Fisik)
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local nameLower = obj.Name:lower()
            
            -- Cek Atribut Berat
            local weight = obj:GetAttribute("Weight") 
                        or obj:GetAttribute("Kg") 
                        or obj:GetAttribute("Mass")
                        or obj:GetAttribute("Size")
            
            if weight and type(weight) == "number" then
                if weight >= CONFIG.MinWeight then
                    foundPet = obj
                    weightFound = weight
                    break
                end
            end
            
            -- Jika tidak ada atribut, coba cek ukuran fisik sebagai indikator kasar
            -- (Hanya fallback jika atribut tidak ada)
            if not weight and (nameLower:find("egg") or nameLower:find("pet")) then
                local size = obj.Size
                local volume = size.X * size.Y * size.Z
                -- Asumsi: Volume > 2 mungkin berat? Ini estimasi.
                if volume > 2 then 
                    foundPet = obj
                    weightFound = "Estimasi (Ukuran)"
                    break
                end
            end
        end
    end

    -- 2. Jika tidak ketemu di workspace, coba cek UI/Inventory (jika ada)
    if not foundPet then
        local gui = player.PlayerGui:FindFirstChild("GUI") or player.PlayerGui:FindFirstChild("UI") or player.PlayerGui:FindFirstChild("ScreenGui")
        if gui then
            -- Cari label yang mengandung angka berat
            for _, child in ipairs(gui:GetDescendants()) do
                if child:IsA("TextLabel") or child:IsA("TextButton") then
                    local text = child.Text
                    local num = tonumber(text:match("%d+%.?%d*"))
                    if num and num >= CONFIG.MinWeight then
                        foundPet = {Name = child.Name, Weight = num}
                        weightFound = num
                        break
                    end
                end
            end
        end
    end

    return foundPet, weightFound
end

-- ==========================================
-- 4. AUTO SERVER HOP
-- ==========================================
function checkAndHop()
    if not isRunning then return end
    
    local now = os.time()
    if now - lastHopTime < cooldownHop then
        updateHUD("Cooldown Hop... (" .. (cooldownHop - (now - lastHopTime)) .. "s)")
        return
    end

    local pet, weight = findHeavyPet()
    
    if pet then
        updateHUD("DITEMUKAN! " .. tostring(weight) .. " KG -> HOP!")
        lastHopTime = now
        
        -- Delay sedikit sebelum hop agar visual ESP terlihat dulu
        wait(1) 
        
        TeleportService:TeleportToPlaceInstance(CONFIG.PlaceID, game.JobId, player)
    else
        updateHUD("Mencari Pet > " .. CONFIG.MinWeight .. " KG...")
    end
end

-- ==========================================
-- 5. AUTOMATIC EVENT
-- ==========================================
function autoEvent()
    local gui = player.PlayerGui:FindFirstChild("GUI") or player.PlayerGui:FindFirstChild("UI")
    if gui then
        local btn = gui:FindFirstChild("EventButton") or gui:FindFirstChild("ActivateEvent") or gui:FindFirstChild("StartEvent") or gui:FindFirstChild("Play")
        if btn and btn.Enabled then
            btn.MouseButton1Click:Fire()
            print("[Auto] Event Clicked!")
        end
    end
    
    local remote = ReplicatedStorage:FindFirstChild("TriggerEvent") or ReplicatedStorage:FindFirstChild("StartEvent")
    if remote then
        remote:FireServer()
    end
end

while true do
    wait(1)
    autoEvent()
    checkAndHop()
end
