if not game:IsLoaded() then 
    game.Loaded:Wait()
end

getgenv().Services = setmetatable({}, {
    __index = function(self, index)
        local service = game:GetService(index)
        self[index] = service
        return service
    end
})

local Players = Services.Players
local HttpService = Services.HttpService
local VirtualUser = Services.VirtualUser
local LocalPlayer = Players.LocalPlayer

if game.PlaceId ~= 286090429 then
    LocalPlayer.Idled:Connect(function()
        VirtualUser:Button2Down(Vector2.new(), workspace.CurrentCamera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(), workspace.CurrentCamera.CFrame)
    end)
end

-- Noclip modulu (N tusu ile ac/kapat, varsayilan: acik)
do
    local RunService = Services.RunService
    local UserInputService = Services.UserInputService

    if getgenv().VertexNoclip == nil then
        getgenv().VertexNoclip = true
    end

    local function setCharacterCollide(character, canCollide)
        if not character then return end
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = canCollide
            end
        end
    end

    RunService.Stepped:Connect(function()
        local character = LocalPlayer.Character
        if not character then return end
        if getgenv().VertexNoclip then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function(character)
        character:WaitForChild("HumanoidRootPart", 10)
        task.wait(0.1)
        if getgenv().VertexNoclip then
            setCharacterCollide(character, false)
        end
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.N then
            getgenv().VertexNoclip = not getgenv().VertexNoclip
            local character = LocalPlayer.Character
            if character then
                setCharacterCollide(character, not getgenv().VertexNoclip)
            end
            print("[Vertex] Noclip: " .. (getgenv().VertexNoclip and "ACIK" or "KAPALI"))
        end
    end)

    print("[Vertex] Noclip modulu yuklendi. Durum: " .. (getgenv().VertexNoclip and "ACIK" or "KAPALI") .. " (N ile ac/kapat)")
end

-- Fly modulu (H tusu ile ac/kapat, varsayilan: kapali)
do
    local RunService = Services.RunService
    local UserInputService = Services.UserInputService

    if getgenv().VertexFly == nil then
        getgenv().VertexFly = false
    end
    getgenv().VertexFlySpeed = 90

    local flying = false
    local bv, bg, conn

    local function getCharacterParts()
        local char = LocalPlayer.Character
        if not char then return nil, nil, nil end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        return char, hum, root
    end

    local function stopFly()
        flying = false
        if conn then
            conn:Disconnect()
            conn = nil
        end
        if bv then pcall(function() bv:Destroy() end) bv = nil end
        if bg then pcall(function() bg:Destroy() end) bg = nil end
        local _, hum = getCharacterParts()
        if hum then
            hum.PlatformStand = false
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
        end
    end

    local function startFly()
        local _, hum, root = getCharacterParts()
        if not hum or not root then return end

        stopFly()
        flying = true
        hum.PlatformStand = true

        bv = Instance.new("BodyVelocity")
        bv.Name = "VertexFlyBV"
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Velocity = Vector3.zero
        bv.Parent = root

        bg = Instance.new("BodyGyro")
        bg.Name = "VertexFlyBG"
        bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        bg.P = 10000
        bg.CFrame = workspace.CurrentCamera and workspace.CurrentCamera.CFrame or root.CFrame
        bg.Parent = root

        conn = RunService.RenderStepped:Connect(function()
            if not getgenv().VertexFly then
                stopFly()
                return
            end

            local _, hum2, root2 = getCharacterParts()
            local cam = workspace.CurrentCamera
            if not hum2 or not root2 or not cam then return end

            if not bv or not bv.Parent or not bg or not bg.Parent then
                bv = Instance.new("BodyVelocity")
                bv.Name = "VertexFlyBV"
                bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                bv.Velocity = Vector3.zero
                bv.Parent = root2

                bg = Instance.new("BodyGyro")
                bg.Name = "VertexFlyBG"
                bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
                bg.P = 10000
                bg.CFrame = cam.CFrame
                bg.Parent = root2
            end

            hum2.PlatformStand = true

            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                move += cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                move -= cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                move -= cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                move += cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                move += Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                move -= Vector3.new(0, 1, 0)
            end

            if move.Magnitude > 0 then
                move = move.Unit * (getgenv().VertexFlySpeed or 90)
            end

            bv.Velocity = move
            bg.CFrame = cam.CFrame
        end)
    end

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.H then
            getgenv().VertexFly = not getgenv().VertexFly
            if getgenv().VertexFly then
                startFly()
            else
                stopFly()
            end
            print("[Vertex] Fly: " .. (getgenv().VertexFly and "ACIK" or "KAPALI") .. " (Hiz: " .. tostring(getgenv().VertexFlySpeed) .. ")")
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        if getgenv().VertexFly then
            startFly()
        end
    end)

    print("[Vertex] Fly modulu yuklendi. Durum: " .. (getgenv().VertexFly and "ACIK" or "KAPALI") .. " (H ile ac/kapat, Hiz: " .. tostring(getgenv().VertexFlySpeed) .. ")")
end

-- Spin / Anti-Aim modulu (G tusu ile ac/kapat, varsayilan: kapali)
do
    local RunService = Services.RunService
    local UserInputService = Services.UserInputService

    if getgenv().VertexSpin == nil then
        getgenv().VertexSpin = false
    end
    getgenv().VertexSpinSpeed = getgenv().VertexSpinSpeed or 100

    local bav
    local angle = 0

    local function getRoot()
        local char = LocalPlayer.Character
        if not char then return nil, nil end
        return char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
    end

    local function stopSpin()
        if bav then
            pcall(function() bav:Destroy() end)
            bav = nil
        end
    end

    local function ensureSpin(root)
        if not root then return end
        if not bav or not bav.Parent then
            bav = Instance.new("BodyAngularVelocity")
            bav.Name = "VertexSpinBAV"
            bav.MaxTorque = Vector3.new(0, math.huge, 0)
            bav.P = math.huge
            bav.Parent = root
        end
        bav.AngularVelocity = Vector3.new(0, getgenv().VertexSpinSpeed or 100, 0)
    end

    RunService.RenderStepped:Connect(function(dt)
        if not getgenv().VertexSpin then
            stopSpin()
            return
        end

        local root, hum = getRoot()
        if not root or not hum then return end

        -- Fly acikken BodyGyro tum yonleri kilitledigi icin aciyi CFrame ile uygula
        if getgenv().VertexFly then
            stopSpin()
            angle = angle + ((getgenv().VertexSpinSpeed or 100) * dt * 1.5)
            local bg = root:FindFirstChild("VertexFlyBG")
            if bg and bg:IsA("BodyGyro") then
                local cam = workspace.CurrentCamera
                if cam then
                    bg.CFrame = cam.CFrame * CFrame.Angles(0, angle, 0)
                end
            else
                root.CFrame = root.CFrame * CFrame.Angles(0, (getgenv().VertexSpinSpeed or 100) * dt * 1.5, 0)
            end
        else
            angle = 0
            ensureSpin(root)
        end
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.G then
            getgenv().VertexSpin = not getgenv().VertexSpin
            if not getgenv().VertexSpin then
                stopSpin()
                angle = 0
            end
            print("[Vertex] Spin/Anti-Aim: " .. (getgenv().VertexSpin and "ACIK" or "KAPALI") .. " (Hiz: " .. tostring(getgenv().VertexSpinSpeed) .. ")")
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        stopSpin()
        angle = 0
        task.wait(0.5)
    end)

    print("[Vertex] Spin/Anti-Aim modulu yuklendi. Durum: " .. (getgenv().VertexSpin and "ACIK" or "KAPALI") .. " (G ile ac/kapat, Hiz: " .. tostring(getgenv().VertexSpinSpeed) .. ")")
end

local request = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

local requestData={cmd="INVITE_BROWSER",args={code="uunZyrPnhV"},nonce=HttpService:GenerateGUID(false)}
pcall(function()
    local req=syn and syn.request or http and http.request or http_request or request
    req({
        Url="http://127.0.0.1:6463/rpc?v=1",
        Method="POST",
        Headers={["Content-Type"]="application/json",["Origin"]="https://discord.com"},
        Body=HttpService:JSONEncode(requestData)
    })
end)

if not shared.VertexLoaded then
    getgenv().module=loadstring(game:HttpGet("https://raw.smokingscripts.org/module"))()
    shared.VertexLoaded=true

    local function loadRemote(url)
        local ok,content=pcall(game.HttpGet,game,url)
        if not ok then return false end
        local fn=loadstring(content)
        if not fn then return false end
        return pcall(fn)
    end

    local placeScript="https://raw.githubusercontent.com/vertex-peak/vertex/main/modules/"..game.PlaceId..".lua"
    if not loadRemote(placeScript) then
        loadRemote("https://raw.githubusercontent.com/vertex-peak/vertex/main/universal")
    end
end