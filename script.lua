--[[
    LE KIM LAM V18 - SELECTIVE EDITION
    - TÍNH NĂNG ĐẶC BIỆT: CHỌN TÊN NGƯỜI MUỐN HIỆN ESP TRONG SERVER
    - PHÍM MỞ MENU: INSERT | GIỮ CHUỘT PHẢI ĐỂ AIM CHẾT
]]

if _G.LKL_Engine then _G.LKL_Engine:Disconnect() end
pcall(function() game:GetService("RunService"):UnbindFromRenderStep("LKL_V18_Engine") end)

local Settings = {
    Aimbot = true,
    Prediction = true,
    PredictAmount = 0.165,
    ESP = true,
    NamesAll = false, -- Hiện tên tất cả
    SelectedPlayers = {}, -- Lưu danh sách những người được chọn hiện tên
    TeamCheck = false,
    AimPart = "Head",
    FOV = 200,
    Smooth = 0.4,
    WalkSpeed = 16,
    InfJump = false,
    NoClip = false
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local mousemoverel = mousemoverel or (Input and Input.MouseMoveRel) or nil

--------------------------------------------------------------------
-- GIAO DIỆN LKL V18 SELECTIVE
--------------------------------------------------------------------

local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 230, 0, 450)
MainFrame.Position = UDim2.new(0.02, 0, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(0, 255, 200)
Stroke.Thickness = 2

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "LKL V18 SELECTIVE"
Title.TextColor3 = Color3.fromRGB(0, 255, 200)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15

local Container = Instance.new("ScrollingFrame", MainFrame)
Container.Size = UDim2.new(1, 0, 1, -50)
Container.Position = UDim2.new(0, 0, 0, 45)
Container.BackgroundTransparency = 1
Container.CanvasSize = UDim2.new(0, 0, 3, 0) -- Tăng độ dài để chứa danh sách player
Container.ScrollBarThickness = 2

local UIList = Instance.new("UIListLayout", Container)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIList.Padding = UDim.new(0, 6)

local function CreateToggle(text, var, color)
    local btn = Instance.new("TextButton", Container)
    btn.Size = UDim2.new(0, 210, 0, 32)
    btn.Text = text .. ": " .. (Settings[var] and "ON" or "OFF")
    btn.BackgroundColor3 = Settings[var] and (color or Color3.fromRGB(0, 120, 100)) or Color3.fromRGB(30, 30, 35)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    Instance.new("UICorner", btn)

    btn.MouseButton1Click:Connect(function()
        Settings[var] = not Settings[var]
        btn.Text = text .. ": " .. (Settings[var] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[var] and (color or Color3.fromRGB(0, 120, 100)) or Color3.fromRGB(30, 30, 35)
    end)
end

-- PHẦN CHỌN NGƯỜI CHƠI
local PlayerListLabel = Instance.new("TextLabel", Container)
PlayerListLabel.Size = UDim2.new(1, 0, 0, 25)
PlayerListLabel.Text = "--- CHỌN NGƯỜI HIỆN TÊN ---"
PlayerListLabel.TextColor3 = Color3.new(1, 1, 0)
PlayerListLabel.BackgroundTransparency = 1
PlayerListLabel.Font = Enum.Font.GothamBold
PlayerListLabel.TextSize = 11

local PlayerButtonsFrame = Instance.new("Frame", Container)
PlayerButtonsFrame.Size = UDim2.new(1, 0, 0, 0) -- Tự động dãn
PlayerButtonsFrame.BackgroundTransparency = 1
local PlayerLayout = Instance.new("UIListLayout", PlayerButtonsFrame)
PlayerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
PlayerLayout.Padding = UDim.new(0, 4)

local function UpdatePlayerList()
    for _, child in pairs(PlayerButtonsFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer then
            local pBtn = Instance.new("TextButton", PlayerButtonsFrame)
            pBtn.Size = UDim2.new(0, 200, 0, 28)
            pBtn.Text = v.DisplayName or v.Name
            pBtn.Font = Enum.Font.GothamMedium
            pBtn.TextSize = 10
            Instance.new("UICorner", pBtn)
            
            -- Cập nhật màu nút dựa trên trạng thái được chọn
            local function UpdateBtnColor()
                pBtn.BackgroundColor3 = Settings.SelectedPlayers[v.Name] and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(45, 45, 50)
                pBtn.TextColor3 = Color3.new(1, 1, 1)
            end

            pBtn.MouseButton1Click:Connect(function()
                Settings.SelectedPlayers[v.Name] = not Settings.SelectedPlayers[v.Name]
                UpdateBtnColor()
            end)
            UpdateBtnColor()
        end
    end
    PlayerButtonsFrame.Size = UDim2.new(1, 0, 0, #Players:GetPlayers() * 32)
end

-- Gọi nạp nút
CreateToggle("Aimbot Lock", "Aimbot")
CreateToggle("Wallhack (Chams)", "ESP")
CreateToggle("Hiện Tên Tất Cả", "NamesAll")
CreateToggle("Nhảy Vô Tận", "InfJump", Color3.fromRGB(130, 0, 255))
CreateToggle("Xuyên Tường", "NoClip", Color3.fromRGB(130, 0, 255))

local RefreshListBtn = Instance.new("TextButton", Container)
RefreshListBtn.Size = UDim2.new(0, 210, 0, 30)
RefreshListBtn.Text = "CẬP NHẬT DANH SÁCH PLAYER"
RefreshListBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
RefreshListBtn.TextColor3 = Color3.new(1, 1, 1)
RefreshListBtn.Font = Enum.Font.GothamBold
RefreshListBtn.TextSize = 10
Instance.new("UICorner", RefreshListBtn)
RefreshListBtn.MouseButton1Click:Connect(UpdatePlayerList)

local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5
FOVCircle.Color = Color3.fromRGB(0, 255, 200)
FOVCircle.Visible = true

--------------------------------------------------------------------
-- ENGINE LOGIC (ESP & AIM)
--------------------------------------------------------------------

RunService:BindToRenderStep("LKL_V18_Engine", 201, function()
    local Center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    FOVCircle.Position = Center
    FOVCircle.Radius = Settings.FOV

    -- XỬ LÝ ESP & NAMES
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character then
            local char = v.Character
            local color = (v.Team == LocalPlayer.Team) and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
            
            -- Chams (Always On)
            if Settings.ESP then
                local hl = char:FindFirstChild("LKL_HL") or Instance.new("Highlight", char)
                hl.Name = "LKL_HL"
                hl.FillColor = color
                hl.Enabled = true
            end

            -- Name ESP (Selective or All)
            local shouldShowName = Settings.NamesAll or Settings.SelectedPlayers[v.Name]
            local tag = char:FindFirstChild("LKL_Tag")
            
            if shouldShowName and char:FindFirstChild("Head") then
                if not tag then
                    tag = Instance.new("BillboardGui", char)
                    tag.Name = "LKL_Tag"
                    tag.Size = UDim2.new(0, 100, 0, 40)
                    tag.StudsOffset = Vector3.new(0, 3, 0)
                    tag.AlwaysOnTop = true
                    local l = Instance.new("TextLabel", tag)
                    l.Size = UDim2.new(1, 0, 1, 0)
                    l.BackgroundTransparency = 1
                    l.Font = Enum.Font.GothamBold
                    l.TextSize = 11
                    l.TextStrokeTransparency = 0
                end
                tag.TextLabel.Text = v.Name
                tag.TextLabel.TextColor3 = color
                tag.Enabled = true
            else
                if tag then tag.Enabled = false end
            end
        end
    end

    -- AIMBOT LOGIC
    if Settings.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = nil
        local dist = Settings.FOV
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild(Settings.AimPart) then
                if Settings.TeamCheck and v.Team == LocalPlayer.Team then continue end
                local root = v.Character:FindFirstChild("HumanoidRootPart")
                if root and v.Character.Humanoid.Health > 0 then
                    local pred = root.Velocity * (Settings.PredictAmount)
                    local pos = v.Character[Settings.AimPart].Position + pred
                    local sPos, onScreen = Camera:WorldToViewportPoint(pos)
                    if onScreen then
                        local m = (Vector2.new(sPos.X, sPos.Y) - Center).Magnitude
                        if m < dist then dist = m target = sPos end
                    end
                end
            end
        end
        if target and mousemoverel then
            mousemoverel((target.X - Center.X) * Settings.Smooth, (target.Y - Center.Y) * Settings.Smooth)
        end
    end
end)

-- Movements & Keybinds
RunService.Heartbeat:Connect(function()
    pcall(function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = Settings.WalkSpeed
            if Settings.NoClip then
                for _, p in pairs(LocalPlayer.Character:GetChildren()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end
    end)
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.InfJump and LocalPlayer.Character then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

UserInputService.InputBegan:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.Insert then MainFrame.Visible = not MainFrame.Visible end
end)

UpdatePlayerList()
print("LE KIM LAM V18 LOADED - SELECTIVE NAMES READY!")
