local Lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptacorp/Kavo-UI-Library/main/source.lua"))()
local Win = Lib.CreateLib("Fix Lag Hub 🚀", "DarkTheme")

-- TAB 1: FIX LAG
local LagTab = Win:NewTab("Fix Lag")
local LagSec = LagTab:NewSection("Giảm lag cho máy")

LagSec:NewButton("Xóa hiệu ứng Lag", "Xóa rác & tắt bóng đổ", function()
    game:GetService("Lighting").GlobalShadows = false
    for _, v in pairs(game.Workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Name == "Decoration" then v:Destroy() end
    end
end)

LagSec:NewToggle("Low Graphics", "Biến hình tròn thành hình vuông để tăng FPS", function(state)
    if state then
        for _, v in pairs(game.Workspace:GetDescendants()) do
            if v:IsA("Cylinder") or v:IsA("Sphere") then v.Shape = "Block" end
        end
    end
end)

-- TAB 2: FLY
local FlyTab = Win:NewTab("Fly")
local FlySec = FlyTab:NewSection("Bay lượn")

local flying = false
local flySpeed = 50
local bv = nil

FlySec:NewButton("On/Off Fly", "Bật/Tắt chế độ bay", function()
    flying = not flying
    if flying then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.Parent = game.Players.LocalPlayer.Character.HumanoidRootPart
    elseif bv then
        bv:Destroy()
    end
end)

FlySec:NewSlider("Tốc độ bay", "Kéo để chỉnh tốc độ", 10, 500, 50, function(v)
    flySpeed = v
end)

spawn(function()
    while wait() do
        if flying and bv then
            bv.Velocity = game.Players.LocalPlayer.Character.Humanoid.MoveDirection * flySpeed
        end
    end
end)
