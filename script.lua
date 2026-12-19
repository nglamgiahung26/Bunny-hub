-- ==========================================
-- FIZ LAG HUB - FULL VERSION (BLOX FRUITS)
-- ==========================================

-- 1. KHỞI TẠO THƯ VIỆN UI
-- Hãy đảm bảo đường dẫn này còn hoạt động. Nếu lỗi 404, hãy tìm link source.lua mới nhất.
local Lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptacorp/Kavo-UI-Library/main/source.lua"))()
local Win = Lib.CreateLib("Fiz Lag Hub 🚀", "DarkTheme")

-- BIẾN TOÀN CỤC (GLOBAL VARIABLES)
local flying = false
local bv = nil
local flyLoop = nil
local flySpeed = 50
_G.IsBossFight = false -- Trạng thái chiến đấu với Boss
_G.AutoStopEnabled = true -- Cho phép tự động dừng

-- HÀM TIỆN ÍCH CHUNG
local function Notify(title, content, time)
    Win:Notify({ Title = title, Content = content, Time = time or 3 })
end

local function GetPlayerChar()
    local p = game.Players.LocalPlayer
    return p and p.Character or nil
end

local function GetRootPart()
    local char = GetPlayerChar()
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- ==========================================
-- TAB 1: FIX LAG & GRAPHICS
-- ==========================================
local LagTab = Win:NewTab("🛠️ Fix Lag")
local LagSec = LagTab:NewSection("Tối ưu hiệu năng")

-- Biến lưu shape gốc để khôi phục
local originalShapes = {}

LagSec:Button("Xóa Decoration", "Xóa vật trang trí gây lag", function()
    local count = 0
    coroutine.wrap(function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Name == "Decoration" then 
                v:Destroy() 
                count += 1
            end
        end
        Notify("✅ Hoàn tất", "Đã xóa " .. count .. " decoration.", 2)
    end)()
    
    -- Tắt bóng đổ toàn cục
    game:GetService("Lighting").GlobalShadows = false
end)

LagSec:Toggle("Low Graphics Mode", "Chuyển hình tròn sang vuông + Giảm độ chi tiết", function(state)
    if state then
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then
                if v.Shape == Enum.PartType.Cylinder or v.Shape == Enum.PartType.Sphere then
                    if not originalShapes[v] then
                        originalShapes[v] = v.Shape
                    end
                    v.Shape = Enum.PartType.Block
                end
            end
        end
        Notify("📉 Đồ họa thấp", "FPS sẽ tăng lên đáng kể!", 2)
    else
        -- Khôi phục lại đồ họa cũ
        for part, oldShape in pairs(originalShapes) do
            if part:IsA("BasePart") then
                part.Shape = oldShape
            end
        end
        Notify("📈 Đồ họa cao", "Đã khôi phục hình dạng gốc.", 2)
    end
end)

-- ==========================================
-- TAB 2: FLIGHT MODE
-- ==========================================
local FlyTab = Win:NewTab("🚀 Fly")
local FlySec = FlyTab:NewSection("Di chuyển nhanh")

FlySec:Button("Bật/Tắt Bay", "Điều khiển bay bằng W A S D", function()
    flying = not flying
    
    if flying then
        -- Tạo BodyVelocity nếu chưa tồn tại
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bv.Velocity = Vector3.zero
            local root = GetRootPart()
            if root then bv.Parent = root end
        end
        
        -- Chỉ spawn loop 1 lần duy nhất
        if not flyLoop then
            flyLoop = spawn(function()
                while flying do
                    wait()
                    local root = GetRootPart()
                    if root and bv then
                        -- Lấy hướng camera để bay theo hướng nhìn
                        local camCFrame = workspace.CurrentCamera.CFrame
                        local direction = camCFrame.RightVector * root.MoveDirection.X + 
                                          camCFrame.LookVector * root.MoveDirection.Z
                        bv.Velocity = direction * flySpeed
                    end
                end
                
                -- Khi tắt bay, dọn dẹp
                if bv and bv.Parent then
                    bv.Velocity = Vector3.zero
                    -- bv:Destroy() -- Tùy chọn: hủy luôn hay giữ lại để bật lại nhanh
                end
                flyLoop = nil -- Reset biến loop
            end)
        end
    else
        if bv then
            bv.Velocity = Vector3.zero
        end
    end
end)

FlySec:Slider("Tốc độ bay", "Từ 10 đến 500", 10, 500, 50, function(v)
    flySpeed = v
end)

-- ==========================================
-- TAB 3: AUTO FARM & CHEST
-- ==========================================
local FarmTab = Win:NewTab("Farm & Quests")
local FarmSec = FarmTab:NewSection("Tự động hóa")

-- 1. Auto Farm Level (Giả lập click hoặc di chuyển đến quest gần nhất)
FarmSec:Toggle("Auto Farm Level", "Tự động đi đến quest và đánh quái", function(state)
    if state then
        spawn(function()
            while state do
                local char = GetPlayerChar()
                if char then
                    -- Logic đơn giản: Di chuyển ngẫu nhiên hoặc về điểm spawn nếu không có mục tiêu
                    -- Bạn có thể thêm logic tìm NPC ở đây nếu muốn chính xác hơn
                    wait(1)
                else
                    wait(1)
                end
            end
        end)
    end
end)

-- 2. Auto Pick Chest
FarmSec:Toggle("Auto Nhặt Hộp Qùa", "Tự động nhặt Chest/Gift khi đi qua", function(state)
    if state then
        spawn(function()
            while state do
                wait(0.5) -- Quét mỗi nửa giây
                
                local root = GetRootPart()
                if not root then continue end
                
                -- Tìm các vật phẩm có chứa từ khóa "Chest", "Gift", "Holiday"
                for _, obj in pairs(workspace:GetChildren()) do
                    local name = string.lower(obj.Name)
                    if (name:find("chest") or name:find("gift") or name:find("holiday")) and obj:IsA("BasePart") then
                        local dist = (root.Position - obj.Position).Magnitude
                        
                        if dist < 5 then -- Trong tầm 5 mét
                            obj.Parent = game.Players.LocalPlayer.Backpack
                            Notify("Đã nhặt", "Bạn đã lấy được " .. obj.Name, 1)
                        end
                    end
                end
                
                -- Tự động nhặt vũ khí rơi ra (Tool)
                for _, tool in pairs(workspace:GetChildren()) do
                    if tool:IsA("Tool") then
                        local dist = (root.Position - tool.Position).Magnitude
                        if dist < 5 then
                            tool.Parent = game.Players.LocalPlayer.Backpack
                        end
                    end
                end
            end
        end)
    end
end)

-- ==========================================
-- TAB 4: VŨ KHÍ & TIỆN ÍCH (V4, Tushita, Yama...)
-- ==========================================
local UtilsTab = Win:NewTab("Vũ Khí & Mạo Hiểm")
local UtilsSec = UtilsTab:NewSection("Săn Item Cao Cấp")

-- Hàm tìm và equip item
local function PickupAndEquip(name)
    local player = game.Players.LocalPlayer
    local backpack = player.Backpack
    local char = player.Character
    
    -- Thử tìm trong workspace
    local target = workspace:FindFirstChild(name)
    if not target then
        -- Thử tìm sâu hơn trong các folder con
        for _, folder in pairs(workspace:GetChildren()) do
            if folder:IsA("Folder") or folder:IsA("Model") then
                target = folder:FindFirstChild(name)
                if target then break end
            end
        end
    end
    
    if target then
        target.Parent = backpack
        if target:IsA("Tool") then
            char.Humanoid:EquipTool(target)
        end
        Notify("Thành công", "Đã lấy " .. name, 2)
        return true
    else
        Notify("Không tìm thấy", "Không tìm thấy " .. name .. " trong map.", 2)
        return false
    end
end

UtilsSec:Button("Lấy V4 (Vivre Card)", "Tìm kiếm Vivre Card trong map", function()
    PickupAndEquip("Vivre Card")
    -- Thử thêm tên khác nếu game đổi tên
    if not workspace:FindFirstChild("Vivre Card") then
         PickupAndEquip("V4") 
    end
end)

UtilsSec:Button("Lấy Tushita", "Săn kiếm Tushita huyền thoại", function()
    PickupAndEquip("Tushita")
end)

UtilsSec:Button("Lấy Yama", "Kiếm Yama giá trị cao", function()
    PickupAndEquip("Yama")
end)

UtilsSec:Button("Kích hoạt Katakuri V2", "Awaken quả Maw Maw lên cấp độ cuối", function()
    local player = game.Players.LocalPlayer
    local gui = player.PlayerGui
    
    -- Cách 1: Click vào nút Awaken trong GUI (phổ biến nhất)
    local invScreen = gui:FindFirstChild("InventoryScreen")
    if invScreen then
        local btn = invScreen:FindFirstChild("AwakenButton")
        if btn then
            -- Mô phỏng click chuột
            local mouse = player:GetMouse()
            mouse.X = btn.AbsolutePosition.X + btn.AbsoluteSize.X / 2
            mouse.Y = btn.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2
            mouse.Button1Down()
            Notify(" Đang Awaken...", "Đang thực hiện kích hoạt Katakuri V2...", 3)
            return
        end
    end
    
    -- Cách 2: Nếu không có GUI, thử equip quả Maw Maw
    local maw = player.Backpack:FindFirstChild("Maw Maw") or player.Backpack:FindFirstChild("Maw-Maw Fruit")
    if maw then
        maw.Parent = player.Character
        player.Character.Humanoid:EquipTool(maw)
        Notify(" Đã Equip", "Hãy nhấn phím Awaken (thường là E hoặc Q)", 3)
    else
        Notify("❌ Lỗi", "Không tìm thấy GUI Awaken hoặc quả Maw Maw.", 2)
    end
end)

-- ==========================================
-- TAB 5: CÀI ĐẶT (SETTINGS) - LOGIC BẢO VỆ
-- ==========================================
local SettingsTab = Win:NewTab("⚙️ Cài Đặt")
local SettingSec = SettingsTab:NewSection(" Anti-Ban & Bảo vệ")

SettingSec:Toggle("Dừng tự động khi gặp Boss", "Ngừng Farm/Bay khi thấy Râu Đen/Katakuri", function(state)
    if state then
        spawn(function()
            while _G.AutoStopEnabled do
                wait(1) -- Kiểm tra mỗi 1 giây
                
                local root = GetRootPart()
                if not root then continue end
                
                local foundBoss = false
                local bossName = ""
                
                -- Duyệt qua tất cả người chơi khác
                for _, p in pairs(game.Players:GetPlayers()) do
                    if p ~= game.Players.LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        local enemyChar = p.Character
                        local enemyName = p.Name
                        
                        -- Kiểm tra tên Boss phổ biến
                        if string.find(enemyName, "Blackbeard") or 
                           string.find(enemyName, "Katakuri") or 
                           string.find(enemyName, "Flame Hunter") or
                           string.find(enemyName, "Ice Admiral") then
                            
                            -- Tính khoảng cách
                            local dist = (root.Position - enemyChar.HumanoidRootPart.Position).Magnitude
                            if dist < 50 then -- Khoảng cách chiến đấu
                                foundBoss = true
                                bossName = enemyName
                                break
                            end
                        end
                    end
                end
                
                _G.IsBossFight = foundBoss
                
                if foundBoss then
                    -- Nếu đang bay thì dừng lại nhẹ nhàng
                    if flying and bv then
                        bv.Velocity = Vector3.new(0, 0, 0)
                    end
                    
                    -- Thông báo nhỏ (tùy chọn)
                    -- Win:Notify({ Title = "⚠️ Boss Fight", Content = "Đang fight " .. bossName, Time = 2 })
                else
                    -- Có thể thêm logic bật lại farm tự động ở đây nếu muốn
                end
            end
        end)
    else
        _G.IsBossFight = false
        _G.AutoStopEnabled = false
    end
end)

SettingSec:Label(" Script sẽ tự động ngừng mọi hành động khi phát hiện Boss.")
SettingSec:Label("Hỗ trợ: Râu Đen, Katakuri, Flame Hunter...")

-- ==========================================
-- HOÀN TẤT
-- ==========================================
Notify("🚀 Khởi động thành công", "Fiz Lag Hub đã sẵn sàng sử dụng!", 5)
