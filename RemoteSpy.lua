-- RemoteSpy Delta Fix v1.2
-- for Speed Draw - Android / Delta Executor
-- Paste directly into Delta > Execute

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- get a UI parent that shows in Delta
local function getUIParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and core then return core end
    return playerGui
end

local uiParent = getUIParent()

if uiParent:FindFirstChild("RemoteSpyGui") then uiParent.RemoteSpyGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RemoteSpyGui"
gui.DisplayOrder = 999999
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = uiParent

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 300, 0, 220)
main.Position = UDim2.new(0, 20, 0, 60)
main.BackgroundColor3 = Color3.fromRGB(25,25,30)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0,10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 28)
title.Position = UDim2.new(0, 8, 0, 4)
title.BackgroundTransparency = 1
title.Text = "RemoteSpy - 0 calls"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local close = Instance.new("TextButton")
close.Text = "X"
close.Size = UDim2.new(0, 26, 0, 26)
close.Position = UDim2.new(1, -30, 0, 4)
close.BackgroundColor3 = Color3.fromRGB(200,60,60)
close.TextColor3 = Color3.new(1,1,1)
close.Font = Enum.Font.GothamBold
close.TextSize = 14
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0,6)
close.MouseButton1Click:Connect(function() gui.Enabled = not gui.Enabled end)

local logBox = Instance.new("ScrollingFrame")
logBox.Size = UDim2.new(1, -16, 1, -70)
logBox.Position = UDim2.new(0, 8, 0, 36)
logBox.BackgroundColor3 = Color3.fromRGB(18,18,22)
logBox.BorderSizePixel = 0
logBox.ScrollBarThickness = 4
logBox.CanvasSize = UDim2.new(0,0,0,0)
logBox.Parent = main
Instance.new("UICorner", logBox).CornerRadius = UDim.new(0,6)

local logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, -8, 1, 0)
logLabel.Position = UDim2.new(0, 4, 0, 0)
logLabel.BackgroundTransparency = 1
logLabel.Text = "-- waiting for remotes --"
logLabel.TextColor3 = Color3.fromRGB(180,255,180)
logLabel.Font = Enum.Font.Code
logLabel.TextSize = 12
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.TextYAlignment = Enum.TextYAlignment.Top
logLabel.TextWrapped = true
logLabel.Parent = logBox

local clearBtn = Instance.new("TextButton")
clearBtn.Text = "Clear"
clearBtn.Size = UDim2.new(0.48, 0, 0, 26)
clearBtn.Position = UDim2.new(0, 8, 1, -30)
clearBtn.BackgroundColor3 = Color3.fromRGB(55,55,65)
clearBtn.TextColor3 = Color3.new(1,1,1)
clearBtn.Font = Enum.Font.GothamBold
clearBtn.TextSize = 13
clearBtn.Parent = main
Instance.new("UICorner", clearBtn).CornerRadius = UDim.new(0,6)

local copyBtn = Instance.new("TextButton")
copyBtn.Text = "Copy Log"
copyBtn.Size = UDim2.new(0.48, 0, 0, 26)
copyBtn.Position = UDim2.new(0.52, 0, 1, -30)
copyBtn.BackgroundColor3 = Color3.fromRGB(88,101,242)
copyBtn.TextColor3 = Color3.new(1,1,1)
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 13
copyBtn.Parent = main
Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0,6)

local logs = {}
local count = 0

local function addLog(text)
    count = count + 1
    title.Text = "RemoteSpy - "..count.." calls"
    table.insert(logs, 1, "["..count.."] "..text)
    if #logs > 50 then table.remove(logs, 51) end
    local full = table.concat(logs, "\n\n")
    logLabel.Text = full
    logLabel.Size = UDim2.new(1, -8, 0, logLabel.TextBounds.Y + 10)
    logBox.CanvasSize = UDim2.new(0, 0, 0, logLabel.TextBounds.Y + 10)
    logBox.CanvasPosition = Vector2.new(0,0)
    print("[RS] "..text)
    warn("[RS] "..text)
end

clearBtn.MouseButton1Click:Connect(function()
    logs = {}; count = 0
    logLabel.Text = "-- cleared --"
    title.Text = "RemoteSpy - 0 calls"
end)

copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(table.concat(logs, "\n\n"))
        copyBtn.Text = "Copied!"
        task.wait(1)
        copyBtn.Text = "Copy Log"
    else
        addLog("setclipboard not supported")
    end
end)

local function safeArgs(args)
    local out = {}
    for i,v in ipairs(args) do
        local t = typeof(v)
        if t == "Vector2" then out[i] = "Vector2.new("..v.X..","..v.Y..")"
        elseif t == "Color3" then out[i] = string.format("Color3.fromRGB(%d,%d,%d)", v.R*255, v.G*255, v.B*255)
        elseif t == "Vector3" then out[i] = "Vector3.new("..v.X..","..v.Y..","..v.Z..")"
        elseif t == "string" then out[i] = string.format("%q", v)
        elseif t == "number" or t == "boolean" then out[i] = tostring(v)
        else out[i] = "<"..t..">"
        end
    end
    return table.concat(out, ", ")
end

local hooked = false
if hookmetamethod then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self,...)
        local method = getnamecallmethod()
        if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
            local args = {...}
            addLog(self:GetFullName()..":"..method.."("..safeArgs(args)..")")
        end
        return oldNamecall(self,...)
    end))
    hooked = true
    addLog("Hooked via hookmetamethod - ready - PlaceId: "..game.PlaceId)
elseif getrawmetatable then
    local mt = getrawmetatable(game)
    setreadonly(mt, false)
    local old = mt.__namecall
    mt.__namecall = newcclosure(function(self,...)
        local method = getnamecallmethod()
        if (method == "FireServer" or method == "InvokeServer") then
            local args = {...}
            addLog(self:GetFullName()..":"..method.."("..safeArgs(args)..")")
        end
        return old(self,...)
    end)
    setreadonly(mt, true)
    hooked = true
    addLog("Hooked via rawmetatable - ready - PlaceId: "..game.PlaceId)
else
    addLog("ERROR: No hookmetamethod found - update Delta")
end

print("[RemoteSpy] loaded, PlaceId:", game.PlaceI    logLabel.Text = "-- cleared --"
    title.Text = "RemoteSpy - 0 calls"
end)

copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(table.concat(logs, "\n\n"))
        copyBtn.Text = "Copied!"
        task.wait(1)
        copyBtn.Text = "Copy Log"
    else
        addLog("setclipboard not supported, long-press the log to copy")
    end
end)

-- Hook
local function safeArgs(args)
    local out = {}
    for i,v in ipairs(args) do
        local t = typeof(v)
        if t == "Vector2" then out[i] = "Vector2.new("..v.X..","..v.Y..")"
        elseif t == "Color3" then out[i] = string.format("Color3.fromRGB(%d,%d,%d)", v.R*255, v.G*255, v.B*255)
        elseif t == "Vector3" then out[i] = "Vector3.new("..v.X..","..v.Y..","..v.Z..")"
        elseif t == "string" then out[i] = string.format("%q", v)
        elseif t == "number" or t == "boolean" then out[i] = tostring(v)
        else out[i] = "<"..t..">"
        end
    end
    return table.concat(out, ", ")
end

local hooked = false
if hookmetamethod then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self,...)
        local method = getnamecallmethod()
        if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
            local args = {...}
            addLog(self:GetFullName()..":"..method.."("..safeArgs(args)..")")
        end
        return oldNamecall(self,...)
    end))
    hooked = true
    addLog("Hooked via hookmetamethod - ready")
elseif getrawmetatable then
    local mt = getrawmetatable(game)
    setreadonly(mt, false)
    local old = mt.__namecall
    mt.__namecall = newcclosure(function(self,...)
        local method = getnamecallmethod()
        if (method == "FireServer" or method == "InvokeServer") then
            local args = {...}
            addLog(self:GetFullName()..":"..method.."("..safeArgs(args)..")")
        end
        return old(self,...)
    end)
    setreadonly(mt, true)
    hooked = true
    addLog("Hooked via rawmetatable - ready")
else
    addLog("ERROR: No hookmetamethod / getrawmetatable found. Check if your executor has a built-in SimpleSpy")
end

print("[RemoteSpy] loaded, PlaceId:", game.PlaceId)
