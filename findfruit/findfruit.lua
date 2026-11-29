repeat
    task.wait()
until game:IsLoaded() and game:GetService("Players").LocalPlayer
if _G.RJR_HUB_findfruit_Loaded then
	return
end
_G.RJR_HUB_findfruit_Loaded = true
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlaceId = game.PlaceId
local JobId = game.JobId

local SCRIPT_URL = "https://rjr-loader.top/script/findfruit"
local DEFAULT_LANGUAGE = "Chinese"
local DEFAULT_AUTO_EXECUTE = true

local function NormalizeLanguage(value)
    if type(value) ~= "string" or value == "" then return nil end
    local low = string.lower(value)
    if low == "english" or low == "en" or low == "eng" then return "English" end
    if low == "chinese" or low == "cn" or low == "zh" or value == "中文" then return "Chinese" end
    return nil
end

local function ReadLanguage()
    local env = getgenv and getgenv()
    if type(env) ~= "table" then return DEFAULT_LANGUAGE end
    local value = NormalizeLanguage(env.language)
    if not value then value = NormalizeLanguage(env.Language) end
    return value or DEFAULT_LANGUAGE
end

local Language = ReadLanguage()
local LangEnglish = (Language == "English")

local LangMap = {
    ["脚本已在运行中，请勿重复执行！"] = "Script is already running, do not execute it again!",
    ["抽果结果"] = "Gacha Result",
    ["跳服搜索出错: "] = "Server hop search error: ",
    ["提示"] = "Notice",
    [" 秒之后自动换服..."] = " seconds until server hop...",
    ["10 分钟定时换服"] = "Timed hop (10 min)",
    ["15 分钟定时换服"] = "Timed hop (15 min)",
    ["20 分钟定时换服"] = "Timed hop (20 min)",
    ["30 分钟定时重连"] = "Timed rejoin (30 min)",
    ["[RJR Hub] 无法辨识果实稀有度，已跳过："] = "[RJR Hub] Cannot identify fruit rarity, skipped: ",
    ["[RJR Hub] 果实: %s | 稀有度: %s | 已发送"] = "[RJR Hub] Fruit: %s | Rarity: %s | sent",
    ["[RJR Hub] 果实: %s | 稀有度: %s | 未选择该稀有度，已跳过"] = "[RJR Hub] Fruit: %s | Rarity: %s | rarity not selected, skipped",
    ["未选择稀有度，将不发送任何通知"] = "No rarity selected, no notifications will be sent",
    ["🍎 目前拿到果实"] = "🍎 Fruit Obtained",
    ["果实"] = "Fruit",
    ["设置"] = "Settings",
    ["选择阵营"] = "Select Team",
    ["海贼"] = "Pirate",
    ["海军"] = "Marine",
    ["自动储存果实"] = "Auto Store Fruit",
    ["自动抽果"] = "Auto Gacha",
    ["开始捡果"] = "Start Fruit Pickup",
    ["Webhook 通知"] = "Webhook Notification",
    ["拿到果实通知"] = "Notify When Fruit Obtained",
    ["已开启果实通知"] = "Fruit notification on",
    ["已关闭果实通知"] = "Fruit notification off",
    ["选择稀有度"] = "Select Rarities",
    ["重置脚本"] = "Reset Script",
    ["将所有配置恢复初始"] = "Restore All Settings",
    ["标记为待重置 下次启动脚本时改为初始设置"] = "Marked for reset, defaults apply on next launch",
    ["配置等待重置"] = "Reset Pending",
    ["下次启动脚本后将完全生效 当前功能不受影响"] = "Applied after next launch, current features unaffected",
    ["重置失败"] = "Reset Failed",
    ["无法保存配置文件 请确认执行器是否支持文件写入"] = "Cannot save config file, make sure your executor supports file write",
    ["换服后自动执行"] = "Auto Execute After Hop",
    ["切换服务器时自动重新加载"] = "Reload automatically when switching servers",
    ["通知"] = "Notice",
    ["已开启自动执行"] = "Auto execute on",
    ["已关闭自动执行"] = "Auto execute off",
    ["未检测到队列API，跳服后无法自动执行"] = "Queue API not found, auto execute will not run after hop",
    ["不支持"] = "Unsupported",
    ["防止闲置被踢出"] = "Prevent AFK Kick",
    ["快捷键"] = "Hotkey",
    ["可更改"] = "Changeable",
    ["停用快捷键"] = "Disable Hotkey",
    ["开启后将禁用快捷键"] = "Hotkey will be disabled",
    ["语言"] = "Language",
    ["切换后跳服仍会保持，重新加载后生效"] = "Kept across server hops, applies after reload",
    ["已切换语言，跳服或重新执行后生效"] = "Language switched, applies after server hop or re-execute",
}

local function T(text)
    if not LangEnglish then return text end
    return LangMap[text] or text
end

local function BuildScriptLoadstring()
    local failLabel = LangEnglish and "Auto execute failed: " or "自动执行失败: "
    local lines = {
        "getgenv().AutoFindFruitPending = (getgenv().AutoFindFruitPending or 0) + 1",
        "getgenv().AutoExecute = true",
        string.format("getgenv().language = %q", Language),
        "task.spawn(function()",
        "    repeat task.wait() until game:IsLoaded()",
        string.format("    local url = %q", SCRIPT_URL),
        "    local src, lastErr = nil, nil",
        "    for attempt = 1, 3 do",
        "        local ok, fetched = pcall(function() return game:HttpGet(url) end)",
        '        if ok and type(fetched) == "string" and #fetched > 0 then',
        "            src = fetched",
        "            break",
        "        end",
        "        lastErr = fetched",
        "        task.wait(2)",
        "    end",
        "    if src then",
        "        local fn, loadErr = loadstring(src)",
        "        if fn then",
        "            local runOk, runErr = pcall(fn)",
        "            if not runOk then lastErr = runErr end",
        "        else",
        "            lastErr = loadErr",
        "        end",
        "    end",
        "    if lastErr then",
        string.format('        pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Auto Find Fruit", Text = %q .. tostring(lastErr), Duration = 12 }) end)', failLabel),
        "    end",
        "end)",
    }
    return table.concat(lines, "\n")
end

local PendingReload = getgenv().AutoFindFruitPending

if getgenv().AutoFindFruitLoaded and not (type(PendingReload) == "number" and PendingReload > 0) then
    local StarterGui = game:GetService("StarterGui")
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Auto Find Fruit",
            Text = T("脚本已在运行中，请勿重复执行！"),
            Duration = 3
        })
    end)
    return
end

getgenv().AutoFindFruitPending = nil
getgenv().AutoFindFruitLoaded = true

local WindUI = loadstring(request({
    Url = "https://rjr-loader.top/script/wind"
}).Body)()

local Window = WindUI:CreateWindow({
    Title         = "RJR",
    Author        = "by kismile",
    Size          = UDim2.fromOffset(580, 460),
    Transparent   = true,
    Theme         = "Dark",
    Acrylic       = false,
    HideSearchBar = false,
    SideBarWidth  = 200,
    OpenButton = {
        Title           = "Auto Find Fruit",
        CornerRadius    = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled         = true,
        OnlyMobile      = false,
        Draggable       = true,
        OnlyIcon        = false,
        Color = ColorSequence.new(Color3.fromHex("#FFFF00"), Color3.fromHex("#FFFF00"))
    }
})

Window:OnDestroy(function()
    getgenv().AutoFindFruitLoaded = nil
end)

_G.SelectTeam = "Marines"

_G.FruitESP = true

_G.AutoStoreFruit = true

_G.AutoRollFruit = false

_G.Tweenfruit = false
_G.ServerHopping = false
_G.HopDelayTime = 10
_G.TELEPORT_COOLDOWN = 1
_G.FruitFlySpeed = 170

_G.LastTeleportTime = 0
_G.IsMovingToFruit = false
_G.LastFruitTime = tick()
_G.ForceHopTriggered = false
_G.HopTargetJobId = nil
_G.HopConfirmConn = nil
_G.ServerHopConn = nil

_G.Fruit_LinearVelocity = nil
_G.Fruit_AntiGravity = nil
_G.Fruit_Attachment = nil
_G.Fruit_TeleportPauseUntil = 0
_G.Fruit_BlockedEntrances = {}
_G.Fruit_LastTeleportTicks = {}
_G.Fruit_TeleportFails = {}

local ServerBrowserRemote = ReplicatedStorage:FindFirstChild("__ServerBrowser")
local VisitedServers = { [JobId] = true }

local Fruit_OrbitOffset = nil
local Fruit_NextOrbitTime = 0

local function ResolveQueueFunction()
    if type(queue_on_teleport) == "function" then
        return queue_on_teleport, "queue_on_teleport"
    end
    if type(queueonteleport) == "function" then
        return queueonteleport, "queueonteleport"
    end
    if type(syn) == "table" and type(syn.queue_on_teleport) == "function" then
        return syn.queue_on_teleport, "syn.queue_on_teleport"
    end
    return nil, "none"
end

local QueueFunction, QueueApiName = ResolveQueueFunction()

local function ReadAutoExecute()
    local env = getgenv and getgenv()
    if type(env) == "table" and type(env.AutoExecute) == "boolean" then
        return env.AutoExecute
    end
    if isfile and isfile("Hub.file") then
        local success, content = pcall(function() return readfile("Hub.file") end)
        if success and type(content) == "string" and content ~= "" then
            return content == "true"
        end
    end
    return DEFAULT_AUTO_EXECUTE
end

_G.AutoExecute = ReadAutoExecute()

local ScriptLoadstring = BuildScriptLoadstring()

local function SaveAutoExecute(value)
    _G.AutoExecute = value
    local env = getgenv and getgenv()
    if type(env) == "table" then
        env.AutoExecute = value
    end
    pcall(function() writefile("Hub.file", value and "true" or "false") end)
end

local LastQueuedSource = nil

local function QueueReExecute()
    if _G.AutoExecute == false then return false end
    if not QueueFunction then return false end
    if LastQueuedSource == ScriptLoadstring then return true end
    local ok = select(1, pcall(QueueFunction, ScriptLoadstring))
    if ok then LastQueuedSource = ScriptLoadstring end
    return ok
end

print(string.format("[Auto Find Fruit] queue api: %s | auto execute: %s", QueueApiName, tostring(_G.AutoExecute)))

_G.AntiAFK_ENABLED = true
_G.AntiAFK_Connection = nil

_G.CurrentKey = "G"
_G.KeyDisabled = false

_G.ReportFruitWebhook = false
_G.WebhookUrl = ""
_G.PingRarities = { "Mythical", "Legendary" }

local function GetFruitList()
    local fruits = {}
    local seen = {}
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local character = LocalPlayer.Character

    local function scan(container)
        if not container then return end
        for _, v in pairs(container:GetChildren()) do
            if v:IsA("Tool") and string.find(v.Name, "Fruit") then
                local name = v:GetAttribute("OriginalName") or v.Name
                if not seen[name] then
                    seen[name] = true
                    table.insert(fruits, name)
                end
            end
        end
    end

    scan(backpack)
    scan(character)
    return fruits
end

local ConfigFolder = "AutoFindFruit_Config"
local ConfigFile = ConfigFolder .. "/settings_" .. tostring(LocalPlayer.UserId) .. ".json"
local ConfigReady = false
local ConfigSaving = false
local ConfigDirty = false

local ConfigKeys = {
    "SelectTeam",
    "FruitESP",
    "AutoStoreFruit",
    "AutoRollFruit",
    "Tweenfruit",
		"AntiAFK_ENABLED",
    "CurrentKey",
    "KeyDisabled",
    "ReportFruitWebhook",
    "WebhookUrl",
    "PingRarities"
}

local function CopyConfigValue(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for key, item in pairs(value) do
        copy[key] = CopyConfigValue(item)
    end
    return copy
end

local function CollectConfig()
    local data = {}
    for _, key in ipairs(ConfigKeys) do
        if _G[key] ~= nil then
            data[key] = CopyConfigValue(_G[key])
        end
    end
    return data
end

local function ApplyConfig(data)
    if type(data) ~= "table" then return end
    for _, key in ipairs(ConfigKeys) do
        if data[key] ~= nil then
            _G[key] = CopyConfigValue(data[key])
        end
    end
end

local function SaveConfig(force)
    if ConfigSaving or (not force and not ConfigDirty) or typeof(writefile) ~= "function" then
        return false
    end
    ConfigSaving = true
    local ok = pcall(function()
        if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(ConfigFolder) then
            makefolder(ConfigFolder)
        end
        writefile(ConfigFile, HttpService:JSONEncode(CollectConfig()))
    end)
    ConfigSaving = false
    if ok then ConfigDirty = false end
    return ok
end

local function LoadConfig()
    if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" or not isfile(ConfigFile) then
        return false
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(ConfigFile))
    end)
    if ok and type(data) == "table" then
        ApplyConfig(data)
        return true
    end
    return false
end

local InitialConfig = CollectConfig()
LoadConfig()
ConfigReady = true

task.spawn(function()
    local lastConfig = nil
    while task.wait(1) do
        if ConfigReady then
            local ok, currentConfig = pcall(function()
                return HttpService:JSONEncode(CollectConfig())
            end)
            if ok and currentConfig ~= lastConfig then
                lastConfig = currentConfig
                ConfigDirty = true
            end
            if ConfigDirty then SaveConfig(true) end
        end
    end
end)

local function SelectTeam()
    local lp = game:GetService("Players").LocalPlayer
    if not lp.Team or lp.Team.Name ~= _G.SelectTeam then
        local args = {
            "SetTeam2",
            _G.SelectTeam
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
end

SelectTeam()

local function round(num)
    return math.floor(num + 0.5)
end

local function clearEspForInstance(v)
    pcall(function()
        if v:FindFirstChild("Handle") and v.Handle:FindFirstChild("NameEsp") then
            v.Handle["NameEsp"]:Destroy()
        end
    end)
end

local function clearAllEsp()
    for _, v in pairs(Workspace:GetChildren()) do
        clearEspForInstance(v)
    end
end

RunService.RenderStepped:Connect(function()
    if not _G.FruitESP then return end

    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("Head") then return end
    local headPos = character.Head.Position

    for _, v in pairs(Workspace:GetChildren()) do
        pcall(function()
            if string.find(v.Name, "Fruit") and v:FindFirstChild("Handle") then
                local handle = v.Handle
                local espName = "NameEsp"
                local dist = round((headPos - handle.Position).Magnitude / 3)
                local displayText = v.Name .. "\n[" .. dist .. "m]"

                local bill = handle:FindFirstChild(espName)
                if not bill then
                    bill = Instance.new("BillboardGui", handle)
                    bill.Name = espName
                    bill.ExtentsOffset = Vector3.new(0, 2, 0)
                    bill.Size = UDim2.new(0, 200, 0, 50)
                    bill.Adornee = handle
                    bill.AlwaysOnTop = true

                    local name = Instance.new("TextLabel", bill)
                    name.Font = Enum.Font.GothamBold
                    name.TextSize = 14
                    name.TextWrapped = true
                    name.Size = UDim2.new(1, 0, 1, 0)
                    name.TextYAlignment = Enum.TextYAlignment.Center
                    name.BackgroundTransparency = 1
                    name.TextStrokeTransparency = 0.2
                    name.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                    name.TextColor3 = Color3.fromRGB(255, 230, 100)
                    name.Text = displayText
                else
                    bill.TextLabel.Text = displayText
                end
            end
        end)
    end
end)

Workspace.ChildRemoved:Connect(function(child)
    clearEspForInstance(child)
end)

_G.FruitStoreBlackList = _G.FruitStoreBlackList or {}
_G.FruitStoreFailCount = _G.FruitStoreFailCount or {}

task.spawn(function()
    while true do
        if _G.AutoStoreFruit then
            pcall(function()
                local containers = {}
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                if backpack then table.insert(containers, backpack) end
                if LocalPlayer.Character then table.insert(containers, LocalPlayer.Character) end
                for _, container in ipairs(containers) do
                    if container then
                        for _, tool in ipairs(container:GetChildren()) do
                            if tool:IsA("Tool") and string.find(tool.Name, "Fruit", 1, true) then
                                local key = tool:GetAttribute("OriginalName") or tool.Name
                                if not _G.FruitStoreBlackList[key] then
                                    local home = tool.Parent
                                    pcall(function()
                                        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("StoreFruit", key, tool)
                                    end)
                                    task.wait(0.2)
                                    if tool.Parent == home then
                                        local fails = (_G.FruitStoreFailCount[key] or 0) + 1
                                        _G.FruitStoreFailCount[key] = fails
                                        if fails >= 3 then
                                            _G.FruitStoreBlackList[key] = true
                                        end
                                    else
                                        _G.FruitStoreFailCount[key] = nil
                                    end
                                end
                            end
                        end
                    end
                end
            end)
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.CharacterAdded:Wait()
        task.wait(3)
    else
        task.wait(3)
    end

    while true do
        if _G.AutoRollFruit then
            local response
            pcall(function()
                local args = {
                    {
                        Context = "Purchase",
                        BoxName = "ZiolesGacha"
                    }
                }
                response = game:GetService("ReplicatedStorage")
                    :WaitForChild("Modules")
                    :WaitForChild("Net")
                    :WaitForChild("RF/GachaNetworkRF")
                    :InvokeServer(unpack(args))
            end)

            if response then
                WindUI:Notify({
                    Title = T("抽果结果"),
                    Content = tostring(response),
                    Duration = 5
                })
            end
            task.wait(600)
        else
            task.wait(1)
        end
    end
end)

local TRANSIT_WAIT_TIME = 2
local TRANSIT_ARRIVE_DIST = 0

local TransitPoints = {
    World1 = {
        { point = Vector3.new(61177, -5, 1954),    dest = Vector3.new(3865, 8, -1926) },
        { point = Vector3.new(4056, -4, -1814),    dest = Vector3.new(61164, 5, 1819) },
        { point = Vector3.new(-4197, 1092, -362),  dest = Vector3.new(-6024, 5469, 2203) },
        { point = Vector3.new(-6022, 5469, 2215),  dest = Vector3.new(-4167, 1092, -347) },
    },
    World2 = {
        { point = Vector3.new(2283, 16, 910),      dest = Vector3.new(-287, 306, 599) },
        { point = Vector3.new(-288, 306, 593),     dest = Vector3.new(2285, 15, 904) },
        { point = Vector3.new(922, 125, 32843),    dest = Vector3.new(-6509, 83, -133) },
        { point = Vector3.new(-6501, 83, -125),    dest = Vector3.new(923, 125, 32853) },
    },
    World3 = {
        { point = Vector3.new(-5060, 317, -3193),  dest = Vector3.new(-12464, 376, -7566) },
        { point = Vector3.new(-12464, 376, -7566), dest = Vector3.new(-5060, 317, -3193) },
        { point = Vector3.new(-5096, 317, -3178),  dest = Vector3.new(-16813, 58, 305) },
        { point = Vector3.new(-5027, 317, -3207),  dest = Vector3.new(5651, 1015, -350) },
    },
}

local function GetWorldTransitPoints()
    local pid = game.PlaceId
    if pid == 2753915549 or pid == 85211729168715 then
        return TransitPoints.World1
    elseif pid == 4442272183 or pid == 79091703265657 then
        return TransitPoints.World2
    elseif pid == 7449423635 or pid == 100117331123089 then
        return TransitPoints.World3
    end
    return {}
end

local function PlanTransitRoute(fromPos, targetPos)
    local portals = GetWorldTransitPoints()
    if #portals == 0 then return {} end

    local bestCost = (targetPos - fromPos).Magnitude
    local bestIndices = {}

    for i, p in ipairs(portals) do
        local cost = (p.point - fromPos).Magnitude + (p.dest - targetPos).Magnitude
        if cost < bestCost then
            bestCost = cost
            bestIndices = { i }
        end
    end

    for i, p in ipairs(portals) do
        for j, q in ipairs(portals) do
            if i ~= j then
                local cost = (p.point - fromPos).Magnitude
                           + (p.dest - q.point).Magnitude
                           + (q.dest - targetPos).Magnitude
                if cost < bestCost then
                    bestCost = cost
                    bestIndices = { i, j }
                end
            end
        end
    end

    local waypoints = {}
    for _, idx in ipairs(bestIndices) do
        table.insert(waypoints, portals[idx].point)
    end
    return waypoints
end

_G.FTP2_Transit = nil
_G.FTP2_TransitTarget = nil

local function ClearFruitFlightComponents()
    if _G.Fruit_LinearVelocity then _G.Fruit_LinearVelocity:Destroy(); _G.Fruit_LinearVelocity = nil end
    if _G.Fruit_AntiGravity then _G.Fruit_AntiGravity:Destroy(); _G.Fruit_AntiGravity = nil end
    if _G.Fruit_Attachment then _G.Fruit_Attachment:Destroy(); _G.Fruit_Attachment = nil end
end

local function SetupFruitFlightComponents(hrp)
    ClearFruitFlightComponents()

    local att = Instance.new("Attachment")
    att.Name = "XuHub_FruitFlightAtt"
    att.Parent = hrp
    _G.Fruit_Attachment = att

    local lv = Instance.new("LinearVelocity")
    lv.Name = "XuHub_FruitFlightVel"
    lv.MaxForce = math.huge
    lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    lv.VectorVelocity = Vector3.new(0, 0, 0)
    lv.Attachment0 = att
    lv.Parent = hrp
    _G.Fruit_LinearVelocity = lv

    local totalMass = 0
    local char = hrp.Parent
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and not part.Massless then
                totalMass = totalMass + part:GetMass()
            end
        end
    end

    local vf = Instance.new("VectorForce")
    vf.Name = "XuHub_FruitAntiGrav"
    vf.ApplyAtCenterOfMass = true
    vf.Attachment0 = att
    vf.Force = Vector3.new(0, totalMass * workspace.Gravity, 0)
    vf.Parent = hrp
    _G.Fruit_AntiGravity = vf
end

local function SetNoCollide(char)
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

local function SetCollide(char)
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            local n = part.Name
            if n == "HumanoidRootPart" or n == "UpperTorso" or n == "LowerTorso" or n == "Head" then
                part.CanCollide = true
            end
        end
    end
end

local function doJump()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum.Jump = true end
end

local function ForceStandUp()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health <= 0 then return end

    if hum.Sit then
        hum.Sit = false
        pcall(function() hum.Jump = true end)
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
    end

    if hrp then
        for _, child in ipairs(hrp:GetChildren()) do
            if child:IsA("Weld") then
                pcall(function() child:Destroy() end)
            elseif child:IsA("Motor6D") then
                local n = string.lower(child.Name)
                if n:find("seat") or n:find("sit") or n:find("vehicle") then
                    pcall(function() child:Destroy() end)
                end
            end
        end
    end
end

local Fruit_OrbitOffset = nil
local Fruit_NextOrbitTime = 0

local function FlyToFruitLogic(targetPos)
    local char = LocalPlayer.Character
    local myHRP = char and char:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end

    if not _G.FTP2_Transit or not _G.FTP2_TransitTarget or (_G.FTP2_TransitTarget - targetPos).Magnitude > 20 then
        _G.FTP2_TransitTarget = targetPos
        local waypoints = PlanTransitRoute(myHRP.Position, targetPos)
        _G.FTP2_Transit = {
            waypoints = waypoints,
            index = 1,
            waiting = false,
            waitUntil = 0
        }
    end

    local flyTarget = targetPos

    if _G.FTP2_Transit and _G.FTP2_Transit.index <= #_G.FTP2_Transit.waypoints then
        local currentWP = _G.FTP2_Transit.waypoints[_G.FTP2_Transit.index]

        local portals = GetWorldTransitPoints()
        local currentPortal = nil
        for _, p in ipairs(portals) do
            if p.point == currentWP then
                currentPortal = p
                break
            end
        end

        local hasTeleported = false
        if currentPortal then
            local distToDest = (myHRP.Position - currentPortal.dest).Magnitude
            local distToTargetFromHere = (myHRP.Position - targetPos).Magnitude
            local distToTargetFromWP = (currentWP - targetPos).Magnitude

            if distToDest <= 200 or (distToTargetFromWP - distToTargetFromHere) > 500 then
                hasTeleported = true
            end
        end

        if hasTeleported then
            _G.FTP2_Transit.waiting = false
            _G.FTP2_Transit.index = _G.FTP2_Transit.index + 1
            if _G.FTP2_Transit.index <= #_G.FTP2_Transit.waypoints then
                flyTarget = _G.FTP2_Transit.waypoints[_G.FTP2_Transit.index]
            else
                flyTarget = targetPos
            end
        elseif _G.FTP2_Transit.waiting then
            if os.clock() >= _G.FTP2_Transit.waitUntil then
                _G.FTP2_Transit.waiting = false
                _G.FTP2_Transit.index = _G.FTP2_Transit.index + 1
            else
                if _G.Fruit_LinearVelocity then
                    _G.Fruit_LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
                end
                myHRP.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                return
            end
        else
            local distToWP = (currentWP - myHRP.Position).Magnitude
            if distToWP <= TRANSIT_ARRIVE_DIST then
                _G.FTP2_Transit.waiting = true
                _G.FTP2_Transit.waitUntil = os.clock() + TRANSIT_WAIT_TIME
                if _G.Fruit_LinearVelocity then
                    _G.Fruit_LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
                end
                myHRP.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                return
            else
                flyTarget = currentWP
            end
        end
    end

    local moveTarget = flyTarget
    if flyTarget == targetPos then
        local now = os.clock()
        if not Fruit_OrbitOffset or now >= Fruit_NextOrbitTime then
            local maxRadius = 20
            local dist = math.random(1, maxRadius)
            local d = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1)
            if d.Magnitude > 0 then d = d.Unit end
            Fruit_OrbitOffset = d * dist
            Fruit_NextOrbitTime = now + 0.05
        end
        moveTarget = targetPos + Fruit_OrbitOffset
    end

    local needSetup = not _G.Fruit_LinearVelocity or _G.Fruit_LinearVelocity.Parent ~= myHRP
    if needSetup then SetupFruitFlightComponents(myHRP) end

    local dir = moveTarget - myHRP.Position
    if dir.Magnitude > 0.1 then
        _G.Fruit_LinearVelocity.VectorVelocity = dir.Unit * (_G.FruitFlySpeed or 350)
    else
        _G.Fruit_LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
    end

    local lookAt = Vector3.new(moveTarget.X, myHRP.Position.Y, moveTarget.Z)
    if (lookAt - myHRP.Position).Magnitude > 0.1 then
        myHRP.CFrame = CFrame.new(myHRP.Position, lookAt)
    end
end

local function StopFruitFlight()
    if _G.Fruit_LinearVelocity then
        _G.Fruit_LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
    end
    ClearFruitFlightComponents()
    Fruit_OrbitOffset = nil
    Fruit_NextOrbitTime = 0
    _G.FTP2_Transit = nil
    _G.FTP2_TransitTarget = nil

    local char = LocalPlayer.Character
    if char then
        SetCollide(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Running) end
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end
end

local function GetActiveFruitCount()
    local count = 0
    for _, v in ipairs(workspace:GetChildren()) do
        if string.find(v.Name, "Fruit") and v:FindFirstChild("Handle") then
            count = count + 1
        end
    end
    return count
end

local function WaitForAllFruitsPicked(timeout)
    local startTime = tick()
    while GetActiveFruitCount() > 0 do
        if not _G.Tweenfruit then return false end
        if tick() - startTime >= timeout then return false end
        task.wait(1)
    end
    return true
end

local ServerCore = {}

local ServerHopCache = { List = nil, Fetching = false }
local HOP_FETCH_TIMEOUT = 20
local HOP_LIST_WAIT = 25
local HOP_TELEPORT_WAIT = 3
local HOP_RETRY_WAIT = 1

local function GetServerBrowser()
    if ServerBrowserRemote and ServerBrowserRemote.Parent then
        return ServerBrowserRemote
    end
    ServerBrowserRemote = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    return ServerBrowserRemote
end

local function FetchServerList(timeout)
    local browser = GetServerBrowser()
    if not browser then return nil end

    local servers, pending = {}, 0
    for page = 1, 100 do
        pending = pending + 1
        task.delay(page * 0.02, function()
            local ok, result = pcall(function() return browser:InvokeServer(page) end)
            if not ok then
                local tries = 0
                repeat
                    task.wait(0.5)
                    tries = tries + 1
                    ok, result = pcall(function() return browser:InvokeServer(page) end)
                until ok or tries >= 2
            end
            if ok and type(result) == "table" then
                for job, info in pairs(result) do
                    if type(info) == "table" then
                        servers[tostring(job)] = {
                            Region = tostring(info.Region or "Unknown"),
                            Count = tonumber(info.Count) or 0,
                            Bounty = tonumber(info.Bounty) or 0
                        }
                    end
                end
            end
            pending = pending - 1
        end)
    end

    local deadline = tick() + (timeout or HOP_FETCH_TIMEOUT)
    while pending > 0 and tick() < deadline do task.wait(0.1) end
    return servers
end

local function GetServerList(forceRefresh)
    if forceRefresh then ServerHopCache.List = nil end
    if ServerHopCache.List then return ServerHopCache.List end

    if ServerHopCache.Fetching then
        local deadline = tick() + HOP_LIST_WAIT
        while ServerHopCache.Fetching and tick() < deadline do task.wait(0.1) end
        return ServerHopCache.List
    end

    ServerHopCache.Fetching = true
    local ok, servers = pcall(FetchServerList, HOP_FETCH_TIMEOUT)
    ServerHopCache.Fetching = false
    if ok and type(servers) == "table" and next(servers) then
        ServerHopCache.List = servers
    end
    return ServerHopCache.List
end

local function PickServer(servers)
    if type(servers) ~= "table" then return nil end

    local matches = {}
    for job in pairs(servers) do
        if job ~= tostring(JobId) and not VisitedServers[job] then
            table.insert(matches, job)
        end
    end
    if #matches == 0 then return nil end
    return matches[math.random(1, #matches)]
end

local function DoTeleport(jobId)
    if not jobId or jobId == "" then return false end

    VisitedServers[jobId] = true
    _G.HopTargetJobId = jobId

    QueueReExecute()

    local browser = GetServerBrowser()
    if browser then
        local success = pcall(function()
            browser:InvokeServer("teleport", jobId)
        end)
        if success then return true end
    end

    local ok = pcall(function()
        local teleportOptions = Instance.new("TeleportOptions")
        teleportOptions.ServerInstanceId = jobId
        TeleportService:TeleportAsync(PlaceId, { LocalPlayer }, teleportOptions)
    end)
    if not ok then
        ok = pcall(function()
            TeleportService:TeleportToPlaceInstance(PlaceId, jobId, LocalPlayer)
        end)
    end
    return ok
end

function ServerCore:TeleportToServer(jobId)
    if not jobId or jobId == "" then
        _G.ServerHopping = false
        return
    end

    local now = tick()
    if (now - _G.LastTeleportTime) < _G.TELEPORT_COOLDOWN then
        task.wait(_G.TELEPORT_COOLDOWN - (now - _G.LastTeleportTime))
    end
    _G.LastTeleportTime = tick()

    task.spawn(function()
        if not DoTeleport(jobId) then
            task.wait(3)
            _G.ServerHopping = false
            _G.HopTargetJobId = nil
        end
    end)
end

function ServerCore:FindAndHop()
    _G.ServerHopping = true

    local startJobId = JobId

    _G.ServerHopConn = task.spawn(function()
        while _G.ServerHopping do
            if game.JobId ~= startJobId then
                _G.ServerHopping = false
                break
            end

            local success, err = pcall(function()
                local servers = GetServerList()
                local targetServerId = PickServer(servers)

                if not targetServerId then
                    servers = GetServerList(true)
                    targetServerId = PickServer(servers)
                end

                if not targetServerId then
                    VisitedServers = { [JobId] = true }
                    targetServerId = PickServer(servers)
                end

                if targetServerId then
                    DoTeleport(targetServerId)

                    local hopDeadline = os.clock() + HOP_TELEPORT_WAIT
                    while _G.ServerHopping and game.JobId == startJobId and os.clock() < hopDeadline do
                        task.wait(0.1)
                    end

                    if game.JobId ~= startJobId then
                        _G.ServerHopping = false
                        return
                    end
                end
            end)

            if not success then
                warn(T("跳服搜索出错: ") .. tostring(err))
            end

            if not _G.ServerHopping then
                break
            end

            task.wait(HOP_RETRY_WAIT)
        end
    end)
end

local function StartServerHopSequence()
    if _G.ServerHopping then return end
    _G.ServerHopping = true

    task.spawn(function()
        for i = _G.HopDelayTime, 1, -1 do
            if not _G.Tweenfruit then
                _G.ServerHopping = false
                return
            end
            if GetActiveFruitCount() > 0 then
                _G.ServerHopping = false
                return
            end
            if WindUI then
                WindUI:Notify({ Title = T("提示"), Content = tostring(i) .. T(" 秒之后自动换服..."), Duration = 1 })
            end
            task.wait(1)
        end

        if _G.Tweenfruit and GetActiveFruitCount() == 0 then
            ServerCore:FindAndHop()
        else
            _G.ServerHopping = false
        end
    end)
end

local function getClosestFruit()
    local char = LocalPlayer.Character
    local pHRP = char and char:FindFirstChild("HumanoidRootPart")
    if not pHRP then return nil end

    local closestFruit = nil
    local shortestDistance = math.huge

    for _, v in ipairs(workspace:GetChildren()) do
        if string.find(v.Name, "Fruit") and v:FindFirstChild("Handle") then
            local dist = (v.Handle.Position - pHRP.Position).Magnitude
            if dist < shortestDistance then
                shortestDistance = dist
                closestFruit = v.Handle
            end
        end
    end
    return closestFruit
end

task.spawn(function()
    local jumpTimer = 0

    local function enterFlyMode(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hum then hum.PlatformStand = true; hum:ChangeState(Enum.HumanoidStateType.Physics) end
        if hrp then SetNoCollide(char) end
    end

    RunService.RenderStepped:Connect(function()
        if not _G.Tweenfruit then
            if _G.IsMovingToFruit then
                StopFruitFlight()
                _G.IsMovingToFruit = false
            end
            return
        end

        local char = LocalPlayer.Character
        if not char then return end

        ForceStandUp()

        local fruitHandle = getClosestFruit()

        if fruitHandle then
            _G.LastFruitTime = tick()
            _G.ForceHopTriggered = false
            _G.IsMovingToFruit = true

            enterFlyMode(char)

            local hrp = char:FindFirstChild("HumanoidRootPart")
            local dist = hrp and (hrp.Position - fruitHandle.Position).Magnitude or math.huge

            if dist <= 8 then
                if hrp then
                    hrp.CFrame = fruitHandle.CFrame + Vector3.new(0, 3, 0)
                end
                if _G.Fruit_LinearVelocity then
                    _G.Fruit_LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
                end
                doJump()
            else
                FlyToFruitLogic(fruitHandle.Position)

                jumpTimer = jumpTimer + 1 / 60
                if jumpTimer >= 0.3 then
                    jumpTimer = 0
                    doJump()
                end
            end
        else
            if _G.IsMovingToFruit then
                StopFruitFlight()
                _G.IsMovingToFruit = false
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.PlatformStand = false
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end
                SetCollide(char)
            end

            if not _G.ServerHopping then
                StartServerHopSequence()
            end
        end
    end)
end)

task.spawn(function()
    while true do
        task.wait(10)
        if _G.Tweenfruit and not _G.ServerHopping then
            local fruitHandle = getClosestFruit()
            if fruitHandle then
                _G.LastFruitTime = tick()
                _G.ForceHopTriggered = false
            else
                if not _G.ForceHopTriggered and (tick() - _G.LastFruitTime) > 300 then
                    _G.ForceHopTriggered = true
                    StartServerHopSequence()
                end
            end
        else
            _G.LastFruitTime = tick()
            _G.ForceHopTriggered = false
        end
    end
end)

task.spawn(function()
    local schedule = {
        { wait = 600, label = T("10 分钟定时换服"), mode = "hop" },
        { wait = 300, label = T("15 分钟定时换服"), mode = "hop" },
        { wait = 300, label = T("20 分钟定时换服"), mode = "hop" },
        { wait = 600, label = T("30 分钟定时重连"), mode = "rejoin" },
    }
    while true do
        for _, entry in ipairs(schedule) do
            task.wait(entry.wait)
            if entry.mode == "hop" then
                if GetActiveFruitCount() > 0 then
                    WaitForAllFruitsPicked(300)
                end
                _G.ServerHopping = false
                StopFruitFlight()
                ServerCore:FindAndHop()
            elseif entry.mode == "rejoin" then
                if GetActiveFruitCount() > 0 then
                    WaitForAllFruitsPicked(300)
                end
                task.wait(4)
                _G.ServerHopping = false
                StopFruitFlight()
                ServerCore:TeleportToServer(JobId)
            end
        end
    end
end)

local function EnableAntiAFK()
    if _G.AntiAFK_Connection then
        _G.AntiAFK_Connection:Disconnect()
        _G.AntiAFK_Connection = nil
    end

    if getconnections then
        for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
            conn:Disable()
        end
    end

    _G.AntiAFK_Connection = LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end

local function DisableAntiAFK()
    if _G.AntiAFK_Connection then
        _G.AntiAFK_Connection:Disconnect()
        _G.AntiAFK_Connection = nil
    end
end

if _G.AntiAFK_ENABLED then
    EnableAntiAFK()
end

local KnownFruits = {}
local WebhookSending = false

local RarityAliases = {
    ["mythical"] = "Mythical",
    ["mythic"] = "Mythical",
    ["神话"] = "Mythical",
    ["legendary"] = "Legendary",
    ["legend"] = "Legendary",
    ["传说"] = "Legendary",
    ["rare"] = "rare",
    ["稀有"] = "rare",
    ["uncommon"] = "uncommon",
    ["罕见"] = "uncommon",
    ["common"] = "common",
    ["普通"] = "common",
}

local function NormalizeRarityTag(input)
    if type(input) ~= "string" then return nil end
    local key = string.lower((string.gsub(input, "%s+", "")))
    if RarityAliases[key] then return RarityAliases[key] end
    local lowerSet = { mythical = "Mythical", legendary = "Legendary", rare = "rare", uncommon = "uncommon", common = "common" }
    return lowerSet[key]
end

local FruitList = {
    ["Dragon-West"]         = { name = "Dragon (West) Fruit", rarity = "Mythical" },
    ["Dragon-East"]         = { name = "Dragon (East) Fruit", rarity = "Mythical" },
    ["Kitsune-Kitsune"]     = { name = "Kitsune Fruit",       rarity = "Mythical" },
    ["Tiger-Tiger"]         = { name = "Tiger Fruit",         rarity = "Mythical" },
    ["Spirit-Spirit"]       = { name = "Spirit Fruit",        rarity = "Mythical" },
    ["Magnet-Magnet"]       = { name = "Magnet Fruit",        rarity = "Mythical" },
    ["Control-Control"]     = { name = "Control Fruit",       rarity = "Mythical" },
    ["Venom-Venom"]         = { name = "Venom Fruit",         rarity = "Mythical" },
    ["Shadow-Shadow"]       = { name = "Shadow Fruit",        rarity = "Mythical" },
    ["Dough-Dough"]         = { name = "Dough Fruit",         rarity = "Mythical" },
    ["T-Rex-T-Rex"]         = { name = "T-Rex Fruit",         rarity = "Mythical" },
    ["Mammoth-Mammoth"]     = { name = "Mammoth Fruit",       rarity = "Mythical" },
    ["Gravity-Gravity"]     = { name = "Gravity Fruit",       rarity = "Mythical" },
    ["Gas-Gas"]             = { name = "Gas Fruit",           rarity = "Mythical" },
    ["Yeti-Yeti"]           = { name = "Yeti Fruit",          rarity = "Mythical" },
    ["Leopard-Leopard"]     = { name = "Leopard Fruit",       rarity = "Mythical" },
    ["Blizzard-Blizzard"]   = { name = "Blizzard Fruit",      rarity = "Legendary" },
    ["Pain-Pain"]           = { name = "Pain Fruit",          rarity = "Legendary" },
    ["Lightning-Lightning"] = { name = "Lightning Fruit",     rarity = "Legendary" },
    ["Portal-Portal"]       = { name = "Portal Fruit",        rarity = "Legendary" },
    ["Phoenix-Phoenix"]     = { name = "Phoenix Fruit",       rarity = "Legendary" },
    ["Sound-Sound"]         = { name = "Sound Fruit",         rarity = "Legendary" },
    ["Spider-Spider"]       = { name = "Spider Fruit",        rarity = "Legendary" },
    ["Creation-Creation"]   = { name = "Creation Fruit",      rarity = "Legendary" },
    ["Love-Love"]           = { name = "Love Fruit",          rarity = "Legendary" },
    ["Buddha-Buddha"]       = { name = "Buddha Fruit",        rarity = "Legendary" },
    ["Quake-Quake"]         = { name = "Quake Fruit",         rarity = "Legendary" },
    ["Magma-Magma"]         = { name = "Magma Fruit",         rarity = "rare" },
    ["Ghost-Ghost"]         = { name = "Ghost Fruit",         rarity = "rare" },
    ["Rubber-Rubber"]       = { name = "Rubber Fruit",        rarity = "rare" },
    ["Light-Light"]         = { name = "Light Fruit",         rarity = "rare" },
    ["String-String"]       = { name = "String Fruit",        rarity = "rare" },
    ["Barrier-Barrier"]     = { name = "Barrier Fruit",       rarity = "rare" },
    ["Revival-Revival"]     = { name = "Revival Fruit",       rarity = "rare" },
    ["Diamond-Diamond"]     = { name = "Diamond Fruit",       rarity = "uncommon" },
    ["Dark-Dark"]           = { name = "Dark Fruit",          rarity = "uncommon" },
    ["Sand-Sand"]           = { name = "Sand Fruit",          rarity = "uncommon" },
    ["Ice-Ice"]             = { name = "Ice Fruit",           rarity = "uncommon" },
    ["Eagle-Eagle"]         = { name = "Eagle Fruit",         rarity = "uncommon" },
    ["Flame-Flame"]         = { name = "Flame Fruit",         rarity = "uncommon" },
    ["Spike-Spike"]         = { name = "Spike Fruit",         rarity = "common" },
    ["Smoke-Smoke"]         = { name = "Smoke Fruit",         rarity = "common" },
    ["Bomb-Bomb"]           = { name = "Bomb Fruit",          rarity = "common" },
    ["Spring-Spring"]       = { name = "Spring Fruit",        rarity = "common" },
    ["Blade-Blade"]         = { name = "Blade Fruit",         rarity = "common" },
    ["Spin-Spin"]           = { name = "Spin Fruit",          rarity = "common" },
    ["Rocket-Rocket"]       = { name = "Rocket Fruit",        rarity = "common" }
}

local FruitByName = {}
local function BuildLookupKey(raw)
    if type(raw) ~= "string" then return nil end
    local key = string.lower(raw)
    key = string.gsub(key, "fruit", "")
    key = string.gsub(key, "[%s_%-%(%)]", "")
    return key
end

for id, data in pairs(FruitList) do
    FruitByName[BuildLookupKey(id)] = data
    FruitByName[BuildLookupKey(data.name)] = data
end

local function GetFruitRarity(fruitName)
    if type(fruitName) ~= "string" or fruitName == "" then return nil end

    for _, data in pairs(FruitList) do
        if data.name == fruitName then
            return data.rarity
        end
    end

    local key = BuildLookupKey(fruitName)
    if key and FruitByName[key] then
        return FruitByName[key].rarity
    end

    local prefix = string.match(fruitName, "^([^%-]+)")
    if prefix then
        local pkey = BuildLookupKey(prefix)
        if pkey and FruitByName[pkey] then
            return FruitByName[pkey].rarity
        end
    end

    return nil
end

local function GetRequestFunc()
    return (syn and syn.request)
        or (http and http.request)
        or (fluxus and fluxus.request)
        or http_request
        or request
end

local function GetSelectedRaritySet()
    local set = {}
    for _, r in ipairs(_G.PingRarities or {}) do
        local norm = NormalizeRarityTag(r)
        if norm then set[norm] = true end
    end
    return set
end

local function SendFruitEmbed(fruitName)
    if _G.WebhookUrl == "" or not _G.WebhookUrl then return end

    local requestFunc = GetRequestFunc()
    if not requestFunc then return end

    local rarity = GetFruitRarity(fruitName)
    if not rarity then
        warn(T("[RJR Hub] 无法辨识果实稀有度，已跳过："), tostring(fruitName))
        return
    end

    if not GetSelectedRaritySet()[rarity] then
        print(string.format(T("[RJR Hub] 果实: %s | 稀有度: %s | 未选择该稀有度，已跳过"),
            tostring(fruitName), tostring(rarity)))
        return
    end

    print(string.format(T("[RJR Hub] 果实: %s | 稀有度: %s | 已发送"),
        tostring(fruitName), tostring(rarity)))

    local displayName = fruitName
    local key = BuildLookupKey(fruitName)
    if key and FruitByName[key] then
        displayName = FruitByName[key].name
    elseif string.find(fruitName, "Fruit", 1, true) == nil then
        displayName = fruitName .. " Fruit"
    end

    local payloadData = {
        ["username"] = "RJR Hub",
        ["content"] = "@everyone",
        ["allowed_mentions"] = { ["parse"] = { "everyone" } },
        ["embeds"] = {{
            ["title"] = T("🍎 目前拿到果实"),
            ["description"] = "```\n" .. displayName .. "\n```",
            ["color"] = 0x7F00FF,
            ["footer"] = {
                ["text"] = "RJR Hub | " .. os.date("%Y-%m-%d %H:%M:%S")
            }
        }}
    }

    requestFunc({
        Url = _G.WebhookUrl,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = HttpService:JSONEncode(payloadData)
    })
end

local function CheckAndSendFruits()
    if WebhookSending then return end
    if _G.WebhookUrl == "" or not _G.WebhookUrl then return end
    if not GetRequestFunc() then return end

    WebhookSending = true

    local newFruits = {}
    for _, name in ipairs(GetFruitList()) do
        if not KnownFruits[name] then
            KnownFruits[name] = true
            table.insert(newFruits, name)
        end
    end

    if #newFruits > 0 then
        for _, name in ipairs(newFruits) do
            SendFruitEmbed(name)
            task.wait(0.5)
        end
    end

    WebhookSending = false
end

task.spawn(function()
    for _, name in ipairs(GetFruitList()) do
        KnownFruits[name] = true
    end

    while true do
        task.wait(2)
        if _G.ReportFruitWebhook then
            CheckAndSendFruits()
        end
    end
end)

local Tabs = {
    Fruit = Window:Tab({ Title = T("果实"), Icon = "leaf" }),
    Webhook = Window:Tab({ Title = "Webhook", Icon = "mail" }),
    Settings = Window:Tab({ Title = T("设置"), Icon = "settings" })
}

Tabs.Fruit:Section({ Title = "Config" })

Tabs.Fruit:Dropdown({
    Title = T("选择阵营"),
    Values = { T("海贼"), T("海军") },
    Value = _G.SelectTeam == "Pirates" and T("海贼") or T("海军"),
    Callback = function(v)
        _G.SelectTeam = v == T("海贼") and "Pirates" or "Marines"
        SelectTeam()
        MarkConfigDirty()
    end,
})

Tabs.Fruit:Section({ Title = T("果实") })

Tabs.Fruit:Toggle({
    Title = "ESP Fruit",
    Value = _G.FruitESP,
    Callback = function(v)
        _G.FruitESP = v
        if not _G.FruitESP then
            clearAllEsp()
        end
    end
})

Tabs.Fruit:Toggle({
    Title = T("自动储存果实"),
    Value = _G.AutoStoreFruit,
    Callback = function(v)
        _G.AutoStoreFruit = v
    end
})

Tabs.Fruit:Toggle({
    Title = T("自动抽果"),
    Value = _G.AutoRollFruit,
    Callback = function(v)
        _G.AutoRollFruit = v
    end
})

Tabs.Fruit:Toggle({
    Title = T("开始捡果"),
    Value = _G.Tweenfruit,
    Callback = function(v)
        _G.Tweenfruit = v
    end
})

Tabs.Webhook:Section({ Title = T("Webhook 通知") })

Tabs.Webhook:Input({
    Title = "Webhook URL",
    Value = _G.WebhookUrl,
    Placeholder = "https://discord.com/api/webhooks/...",
    Callback = function(text)
        _G.WebhookUrl = text
    end
})

Tabs.Webhook:Toggle({
    Title = T("拿到果实通知"),
    Value = _G.ReportFruitWebhook,
    Callback = function(state)
        _G.ReportFruitWebhook = state
        WindUI:Notify({
            Title = T("Webhook 通知"),
            Content = state and T("已开启果实通知") or T("已关闭果实通知"),
            Duration = 3
        })
    end
})

Tabs.Webhook:Dropdown({
    Title = T("选择稀有度"),
    Values = { "Mythical", "Legendary", "rare", "uncommon", "common" },
    Value = _G.PingRarities,
    Multi = true,
    AllowNone = true,
    Callback = function(selected)
        local normalized = {}
        for _, r in ipairs(selected or {}) do
            local norm = NormalizeRarityTag(r)
            if norm then table.insert(normalized, norm) end
        end
        _G.PingRarities = normalized
        if #normalized == 0 then
            WindUI:Notify({
                Title = T("Webhook 通知"),
                Content = T("未选择稀有度，将不发送任何通知"),
                Duration = 5
            })
        end
    end
})

Tabs.Settings:Section({ Title = T("语言") })

Tabs.Settings:Dropdown({
    Title = T("语言"),
    Desc = T("切换后跳服仍会保持，重新加载后生效"),
    Values = { "Chinese", "English" },
    Value = Language,
    Callback = function(selected)
        local chosen = NormalizeLanguage(selected) or DEFAULT_LANGUAGE
        Language = chosen
        local env = getgenv and getgenv()
        if type(env) == "table" then
            env.language = chosen
        end
        ScriptLoadstring = BuildScriptLoadstring()
        WindUI:Notify({
            Title = T("语言"),
            Content = T("已切换语言，跳服或重新执行后生效"),
            Duration = 4
        })
    end
})

Tabs.Settings:Section({ Title = T("重置脚本") })

Tabs.Settings:Button({
    Title = T("将所有配置恢复初始"),
    Icon = "trash-2",
    Desc = T("标记为待重置 下次启动脚本时改为初始设置"),
    Callback = function()
        local ok = pcall(function()
            if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(ConfigFolder) then
                makefolder(ConfigFolder)
            end
            if typeof(writefile) == "function" then
                writefile(ConfigFile, HttpService:JSONEncode(InitialConfig))
            end
        end)

        if ok then
            WindUI:Notify({
                Title = T("配置等待重置"),
                Content = T("下次启动脚本后将完全生效 当前功能不受影响"),
                Duration = 4
            })
        else
            WindUI:Notify({
                Title = T("重置失败"),
                Content = T("无法保存配置文件 请确认执行器是否支持文件写入"),
                Duration = 4
            })
        end
    end
})

Tabs.Settings:Section({ Title = T("设置") })

Tabs.Settings:Toggle({
    Title = T("换服后自动执行"),
    Desc = QueueFunction and T("切换服务器时自动重新加载") or T("未检测到队列API，跳服后无法自动执行"),
    Value = _G.AutoExecute,
    Callback = function(v)
        SaveAutoExecute(v)

        if v then
            if QueueFunction then
                WindUI:Notify({
                    Title = T("通知"),
                    Content = T("已开启自动执行"),
                    Duration = 3
                })
            else
                WindUI:Notify({
                    Title = T("不支持"),
                    Content = T("未检测到队列API，跳服后无法自动执行"),
                    Duration = 5
                })
            end
        else
            WindUI:Notify({
                Title = T("通知"),
                Content = T("已关闭自动执行"),
                Duration = 3
            })
        end
    end
})

Tabs.Settings:Toggle({
    Title    = "Anti AFK",
    Desc     = T("防止闲置被踢出"),
    Value    = _G.AntiAFK_ENABLED,
    Callback = function(v)
        _G.AntiAFK_ENABLED = v
        if _G.AntiAFK_ENABLED then
            EnableAntiAFK()
        else
            DisableAntiAFK()
        end
    end
})

Tabs.Settings:Keybind({
    Title = T("快捷键"),
    Desc = T("可更改"),
    Value = _G.CurrentKey,
    Callback = function(v)
        _G.CurrentKey = v

        if not _G.KeyDisabled then
            Window:SetToggleKey(Enum.KeyCode[v])
        end
    end
})

Tabs.Settings:Toggle({
    Title = T("停用快捷键"),
    Desc = T("开启后将禁用快捷键"),
    Value = _G.KeyDisabled,
    Callback = function(state)
        _G.KeyDisabled = state

        if state then
            Window:SetToggleKey(nil)
        else
            Window:SetToggleKey(Enum.KeyCode[_G.CurrentKey])
        end
    end
})

task.spawn(function()
    task.wait()

    if _G.AutoExecute then
        if not QueueFunction then
            if WindUI then
                WindUI:Notify({
                    Title = T("不支持"),
                    Content = T("未检测到队列API，跳服后无法自动执行"),
                    Duration = 6
                })
            end
            return
        end
        pcall(function() writefile("Hub.file", "true") end)
    else
        pcall(function() writefile("Hub.file", "false") end)
    end
end)

loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/a46598a31275499e3b441f1d7e521439.lua"))()
