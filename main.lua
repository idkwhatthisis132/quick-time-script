--[[
    Auto Shoot Script with Table Detection
]]

-- Load WindUI
local WindUI

do
    local ok, result = pcall(function()
        return require("./src/Init")
    end)
    
    if ok then
        WindUI = result
    else 
        WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
    end
end

-- Create Window
local Window = WindUI:CreateWindow({
    Title = "Quick Time",
    Author = "by tagy on roblox",
    Folder = "autoshoot",
    NewElements = true,
})

-- Variables
local DetectedTableID = nil
local DetectionActive = false
local AutoShootEnabled = false
local AutoCookieEnabled = false
local AutoTvEnabled = false
local AutoCupGameEnabled = false
local AutoLightSetEnabled = false

-- Hook console output to detect "Memory Client Clicked" messages
local oldPrint = print
local function hookConsoleOutput()
    print = function(...)
        local args = {...}
        local message = table.concat(args, " ")
        
        -- Check if message contains "Memory Client Clicked"
        if message:match("Memory Client Clicked") then
            -- Extract the sequence from the message
            WindUI:Notify({
                Title = "Memory Client Clicked",
                Content = message,
            })
            print("Detected:", message)
        end
        
        -- Call original print
        return oldPrint(...)
    end
end

-- Enable console monitoring
hookConsoleOutput()

-- Main Tab
local MainTab = Window:Tab({
    Title = "Main",
    Icon = "house",
})

-- Detect Tables Button (sets up hook once)
MainTab:Button({
    Title = "Detect Tables",
    Desc = "Required for the script to work, click this first before using any other table",
    Color = Color3.fromHex("#30ff6a"),
    Icon = "radar",
    Callback = function()
        if DetectionActive then
            WindUI:Notify({
                Title = "Detection Active",
                Content = "Table detection is already running!",
            })
            return
        end
        
        DetectionActive = true
        
        -- Set up the hook (runs automatically whenever JOIN is called)
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            
            -- Detect and store table ID
            if method == "InvokeServer" and self.Name == "PartyManagement" then
                if args[1] == "JOIN" and args[2] then
                    DetectedTableID = args[2]
                    oldPrint("Detected Table ID:", DetectedTableID)
                    task.spawn(function()
                        WindUI:Notify({
                            Title = "Table Detected",
                            Content = "Table ID: " .. tostring(DetectedTableID),
                        })
                    end)
                end
            end
            
            -- Always call the original function
            return oldNamecall(self, ...)
        end)
        
        WindUI:Notify({
            Title = "Detection Started",
            Content = "Detection is now active! Join a table to detect it.",
        })
        
        oldPrint("Table detection hook activated")
    end
})

MainTab:Space()

-- Auto Shoot Targets Toggle
MainTab:Toggle({
    Title = "Auto Shoot Targets",
    Desc = "Automatically clicks on targets in the detected table",
    Default = false,
    Callback = function(state)
        AutoShootEnabled = state
        
        if state then
            if not DetectedTableID then
                WindUI:Notify({
                    Title = "Error",
                    Content = "No table detected! Click 'Detect Tables' first.",
                })
                AutoShootEnabled = false
                return
            end
            
            WindUI:Notify({
                Title = "Auto Shoot Enabled",
                Content = "Now shooting targets automatically",
            })
            
            -- Auto shoot loop (runs continuously)
            task.spawn(function()
                local VIM = game:GetService("VirtualInputManager")
                local Camera = workspace.CurrentCamera
                
                while AutoShootEnabled do
                    local clickedTargets = {} -- Reset each cycle to allow re-clicking
                    
                    if DetectedTableID then
                        local tableObject = workspace.Tables:FindFirstChild(DetectedTableID)
                        
                        if tableObject then
                            -- Look for ALL descendants named "Target"
                            for _, child in pairs(tableObject:GetDescendants()) do
                                if child.Name == "Target" and child:IsA("Model") then
                                    -- Only click if we haven't clicked this target in this cycle
                                    if not clickedTargets[child] then
                                        -- Find ANY MeshPart in the Target model
                                        for _, part in pairs(child:GetChildren()) do
                                            if part:IsA("MeshPart") then
                                                local screenPos, onScreen = Camera:WorldToScreenPoint(part.Position)
                                                
                                                if onScreen then
                                                    -- Auto click on screen
                                                    VIM:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, true, game, 1)
                                                    task.wait(0.01)
                                                    VIM:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, false, game, 1)
                                                    
                                                    clickedTargets[child] = true
                                                    oldPrint("Auto-clicked target MeshPart")
                                                    break
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                    
                    task.wait(0.05) -- Fast continuous checking
                end
            end)
        else
            WindUI:Notify({
                Title = "Auto Shoot Disabled",
                Content = "Stopped shooting targets",
            })
        end
    end
})

MainTab:Space()

-- Auto Cookie Toggle
MainTab:Toggle({
    Title = "Auto Cookie",
    Desc = "Deletes Outside and OutsideCookie from cookie",
    Default = false,
    Callback = function(state)
        AutoCookieEnabled = state
        
        if state then
            if not DetectedTableID then
                WindUI:Notify({
                    Title = "Error",
                    Content = "No table detected! Click 'Detect Tables' first.",
                })
                AutoCookieEnabled = false
                return
            end
            
            WindUI:Notify({
                Title = "Auto Cookie Enabled",
                Content = "Processing cookie",
            })
            
            -- Process cookie
            task.spawn(function()
                if DetectedTableID then
                    local tableObject = workspace.Tables:FindFirstChild(DetectedTableID)
                    
                    if tableObject then
                        -- Look for cookies (any descendant ending with "Cookie")
                        for _, descendant in pairs(tableObject:GetDescendants()) do
                            if descendant.Name:match("Cookie$") and descendant:IsA("Model") then
                                oldPrint("Found cookie:", descendant.Name)
                                
                                -- Delete "Outside" and "OutsideCookie"
                                local outside = descendant:FindFirstChild("Outside")
                                local outsideCookie = descendant:FindFirstChild("OutsideCookie")
                                
                                if outside then
                                    outside:Destroy()
                                    oldPrint("Deleted: Outside")
                                end
                                
                                if outsideCookie then
                                    outsideCookie:Destroy()
                                    oldPrint("Deleted: OutsideCookie")
                                end
                                
                                WindUI:Notify({
                                    Title = "Cookie Cleared!",
                                    Content = "Nothing can damage you, do your cookie freely!",
                                })
                                
                                break
                            end
                        end
                    end
                end
            end)
        else
            WindUI:Notify({
                Title = "Auto Cookie Disabled",
                Content = "Toggle disabled",
            })
        end
    end
})

MainTab:Space()

-- Auto TV Toggle
MainTab:Toggle({
    Title = "Auto Tv",
    Desc = "Records TV color changes and flashes them in order",
    Default = false,
    Callback = function(state)
        AutoTvEnabled = state
        
        if state then
            if not DetectedTableID then
                WindUI:Notify({
                    Title = "Error",
                    Content = "No table detected! Click 'Detect Tables' first.",
                })
                AutoTvEnabled = false
                return
            end
            
            WindUI:Notify({
                Title = "Auto TV Enabled",
                Content = "Watching for TV color changes",
            })
            
            task.spawn(function()
                while AutoTvEnabled do
                    if DetectedTableID then
                        local tableObject = workspace.Tables:FindFirstChild(DetectedTableID)
                        
                        if tableObject then
                            local tvStack = tableObject:FindFirstChild("TvStack", true)
                            
                            if tvStack then
                                WindUI:Notify({
                                    Title = "TvStack Found",
                                    Content = "Waiting for color changes to begin",
                                })
                                
                                local changeSequence = {}
                                local initialColors = {}
                                local faceFlashing = {} -- tracks if face is currently flashed or not
                                local connections = {}
                                local totalUniqueModels = {}
                                local recordingDone = false
                                
                                -- Find all unique parent models that have a Face
                                for _, descendant in pairs(tvStack:GetDescendants()) do
                                    if descendant.Name == "Face" and descendant:IsA("MeshPart") then
                                        initialColors[descendant] = descendant.Color
                                        faceFlashing[descendant] = false
                                        local parentName = descendant.Parent.Name
                                        if not totalUniqueModels[parentName] then
                                            totalUniqueModels[parentName] = true
                                        end
                                        oldPrint("Found Face in:", parentName)
                                    end
                                end
                                
                                -- Count unique models
                                local totalCount = 0
                                for _ in pairs(totalUniqueModels) do
                                    totalCount = totalCount + 1
                                end
                                
                                oldPrint("Total unique TV models found:", totalCount)
                                WindUI:Notify({
                                    Title = "Monitoring",
                                    Content = "Found " .. totalCount .. " TVs to watch",
                                })
                                
                                -- Connect signals
                                for _, descendant in pairs(tvStack:GetDescendants()) do
                                    if descendant.Name == "Face" and descendant:IsA("MeshPart") then
                                        local face = descendant
                                        local conn = face:GetPropertyChangedSignal("Color"):Connect(function()
                                            if AutoTvEnabled and not recordingDone then
                                                local parentName = face.Parent.Name
                                                
                                                -- Only record when going FROM initial TO different (not reverting back)
                                                if face.Color ~= initialColors[face] and not faceFlashing[face] then
                                                    faceFlashing[face] = true -- Mark as currently flashed
                                                    table.insert(changeSequence, face)
                                                    oldPrint("TV flashed:", parentName, "Position:", #changeSequence)
                                                    WindUI:Notify({
                                                        Title = "Recorded #" .. #changeSequence,
                                                        Content = parentName .. " flashed",
                                                    })
                                                elseif face.Color == initialColors[face] then
                                                    -- Reverted back to original, reset so it can be recorded again
                                                    faceFlashing[face] = false
                                                end
                                            end
                                        end)
                                        table.insert(connections, conn)
                                    end
                                end
                                
                                -- Wait for sequence to complete (1.5 seconds of no new changes)
                                local lastCount = 0
                                local lastCountTime = tick()
                                
                                while AutoTvEnabled and not recordingDone do
                                    if #changeSequence ~= lastCount then
                                        lastCount = #changeSequence
                                        lastCountTime = tick()
                                        oldPrint("Sequence updated, count:", #changeSequence)
                                    end
                                    
                                    -- Stop recording after 1.5 seconds of no new changes
                                    if #changeSequence > 0 and (tick() - lastCountTime) > 1.5 then
                                        recordingDone = true
                                        oldPrint("Recording complete after 1.5s timeout")
                                    end
                                    
                                    task.wait(0.05)
                                end
                                
                                -- Disconnect all signals
                                for _, conn in ipairs(connections) do
                                    conn:Disconnect()
                                end
                                
                                -- Flash each face white in recorded order
                                if #changeSequence > 0 then
                                    local sequenceNames = {}
                                    for _, face in ipairs(changeSequence) do
                                        table.insert(sequenceNames, face.Parent.Name)
                                    end
                                    
                                    local sequenceString = table.concat(sequenceNames, ", ")
                                    
                                    WindUI:Notify({
                                        Title = "Full Sequence Recorded!",
                                        Content = "Total: " .. #changeSequence .. " - " .. sequenceString,
                                    })
                                    
                                    task.wait(0.5)
                                    
                                    WindUI:Notify({
                                        Title = "Flashing Sequence",
                                        Content = "Watch the faces flash in order",
                                    })
                                    
                                    -- Flash each face white for 0.8 seconds in order
                                    for i, face in ipairs(changeSequence) do
                                        if face and face.Parent then
                                            local originalColor = face.Color
                                            
                                            face.Color = Color3.fromRGB(255, 255, 255)
                                            WindUI:Notify({
                                                Title = "Flashing " .. i .. " of " .. #changeSequence,
                                                Content = face.Parent.Name,
                                            })
                                            
                                            task.wait(0.7)
                                            
                                            face.Color = originalColor
                                            
                                            task.wait(0.1)
                                        end
                                    end
                                    
                                    WindUI:Notify({
                                        Title = "Sequence Complete!",
                                        Content = "Order: " .. sequenceString,
                                    })
                                end
                            end
                        end
                    end
                    
                    task.wait(2)
                end
            end)
        else
            WindUI:Notify({
                Title = "Auto TV Disabled",
                Content = "Stopped watching TVs",
            })
        end
    end
})

MainTab:Space()

-- Auto Cup Game Toggle
MainTab:Toggle({
    Title = "Auto Cup Game",
    Desc = "Deletes cup contents except Hitbox",
    Default = false,
    Callback = function(state)
        AutoCupGameEnabled = state
        
        if state then
            if not DetectedTableID then
                WindUI:Notify({
                    Title = "Error",
                    Content = "No table detected! Click 'Detect Tables' first.",
                })
                AutoCupGameEnabled = false
                return
            end
            
            WindUI:Notify({
                Title = "Auto Cup Game Enabled",
                Content = "Processing cups",
            })
            
            -- Delete cup contents except Hitbox
            task.spawn(function()
                if DetectedTableID then
                    local tableObject = workspace.Tables:FindFirstChild(DetectedTableID)
                    
                    if tableObject then
                        oldPrint("Looking for cups in table:", DetectedTableID)
                        
                        -- Search through all descendants for Cup1, Cup2, Cup3
                        local foundCups = false
                        
                        for _, descendant in pairs(tableObject:GetDescendants()) do
                            if descendant.Name == "Cup1" or descendant.Name == "Cup2" or descendant.Name == "Cup3" then
                                foundCups = true
                                oldPrint("Found", descendant.Name, "- deleting contents except Hitbox")
                                
                                -- Delete everything EXCEPT Hitbox
                                for _, part in pairs(descendant:GetDescendants()) do
                                    if part.Name ~= "Hitbox" and part ~= descendant then
                                        part:Destroy()
                                        oldPrint("Deleted", part.Name, "in", descendant.Name)
                                    end
                                end
                            end
                        end
                        
                        if foundCups then
                            WindUI:Notify({
                                Title = "Cups Cleared!",
                                Content = "Just click the ball, the hitbox is still there!",
                            })
                        else
                            WindUI:Notify({
                                Title = "No Cups Found",
                                Content = "Could not find Cup1, Cup2, or Cup3",
                            })
                            oldPrint("No cups found in table")
                        end
                    end
                end
            end)
        else
            WindUI:Notify({
                Title = "Auto Cup Game Disabled",
                Content = "Toggle disabled",
            })
        end
    end
})

MainTab:Space()

-- Auto Light Set Toggle
MainTab:Toggle({
    Title = "Auto Light Set",
    Desc = "Monitors lights and clicks buzzer when they turn black",
    Default = false,
    Callback = function(state)
        AutoLightSetEnabled = state
        
        if state then
            if not DetectedTableID then
                WindUI:Notify({
                    Title = "Error",
                    Content = "No table detected! Click 'Detect Tables' first.",
                })
                AutoLightSetEnabled = false
                return
            end
            
            WindUI:Notify({
                Title = "Auto Light Set Enabled",
                Content = "Monitoring light colors",
            })
            
            -- Auto light set loop (continuously monitors)
            task.spawn(function()
                local VIM = game:GetService("VirtualInputManager")
                local Camera = workspace.CurrentCamera
                
                while AutoLightSetEnabled do
                    if DetectedTableID then
                        local tableObject = workspace.Tables:FindFirstChild(DetectedTableID)
                        
                        if tableObject then
                            -- Find LightSet
                            local lightSet = tableObject:FindFirstChild("LightSet")
                            
                            if lightSet then
                                oldPrint("Found LightSet")
                                
                                -- Find 3 LightParts
                                local lightParts = {}
                                
                                for _, descendant in pairs(lightSet:GetDescendants()) do
                                    if descendant.Name == "LightPart" and #lightParts < 3 then
                                        table.insert(lightParts, descendant)
                                    end
                                end
                                
                                if #lightParts == 3 then
                                    oldPrint("Found 3 LightParts - waiting for Crimson")
                                    
                                    -- Wait until all 3 are Crimson
                                    local allCrimson = false
                                    
                                    while AutoLightSetEnabled and not allCrimson do
                                        allCrimson = true
                                        for _, lightPart in pairs(lightParts) do
                                            if lightPart.BrickColor.Name ~= "Crimson" then
                                                allCrimson = false
                                                break
                                            end
                                        end
                                        task.wait(0.05)
                                    end
                                    
                                    if allCrimson then
                                        oldPrint("All Crimson! Watching for Black...")
                                        
                                        -- Now be VERY quick and check for Black
                                        while AutoLightSetEnabled do
                                            local allBlack = true
                                            for _, lightPart in pairs(lightParts) do
                                                if lightPart.BrickColor.Name ~= "Black" then
                                                    allBlack = false
                                                    break
                                                end
                                            end
                                            
                                            if allBlack then
                                                WindUI:Notify({
                                                    Title = "LIGHTS TURNED BLACK!",
                                                    Content = "All 3 LightParts are now Black!",
                                                })
                                                
                                                -- Find and click Buzzer's Hitbox
                                                local buzzer = lightSet:FindFirstChild("Buzzer")
                                                if buzzer then
                                                    local hitbox = buzzer:FindFirstChild("Hitbox")
                                                    if hitbox then
                                                        local screenPos, onScreen = Camera:WorldToScreenPoint(hitbox.Position)
                                                        
                                                        if onScreen then
                                                            VIM:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, true, game, 1)
                                                            task.wait(0.05)
                                                            VIM:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, false, game, 1)
                                                            
                                                            WindUI:Notify({
                                                                Title = "Buzzer Clicked!",
                                                                Content = "Clicked Hitbox successfully",
                                                            })
                                                            oldPrint("Clicked Buzzer Hitbox")
                                                        end
                                                    end
                                                end
                                                
                                                break
                                            end
                                            
                                            task.wait(0.01) -- Very fast checking
                                        end
                                    end
                                end
                            end
                        end
                    end
                    
                    task.wait(2) -- Wait before next cycle
                end
            end)
        else
            WindUI:Notify({
                Title = "Auto Light Set Disabled",
                Content = "Stopped monitoring lights",
            })
        end
    end
})

MainTab:Space()

-- Auto Button Mash Toggle
MainTab:Toggle({
    Title = "Auto Button Mash",
    Desc = "Automatically clicks the closest ButtonMash hitbox rapidly",
    Default = false,
    Callback = function(state)
        -- Note: Changed to a local variable inside the loop scope to prevent conflicts
        local AutoButtonMashEnabled = state
        
        if state then
            if not DetectedTableID then
                WindUI:Notify({
                    Title = "Error",
                    Content = "No table detected! Click 'Detect Tables' first.",
                })
                return
            end
            
            WindUI:Notify({
                Title = "Auto Button Mash Enabled",
                Content = "Finding closest ButtonMash...",
            })
            
            task.spawn(function()
                local VIM = game:GetService("VirtualInputManager")
                local Camera = workspace.CurrentCamera
                local Players = game:GetService("Players")
                local LocalPlayer = Players.LocalPlayer
                
                while AutoButtonMashEnabled do
                    if DetectedTableID then
                        local tableObject = workspace.Tables:FindFirstChild(DetectedTableID)
                        
                        if tableObject and LocalPlayer.Character then
                            local humanoidRootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            
                            if humanoidRootPart then
                                local buttonMashModels = {}
                                
                                for _, descendant in pairs(tableObject:GetDescendants()) do
                                    if descendant:IsA("Model") and descendant.Name:match("^ButtonMash") then
                                        table.insert(buttonMashModels, descendant)
                                    end
                                end
                                
                                if #buttonMashModels > 0 then
                                    local closestModel = nil
                                    local closestDistance = math.huge
                                    
                                    for _, model in pairs(buttonMashModels) do
                                        local part = model:FindFirstChildOfClass("BasePart", true)
                                        local modelPosition = model.PrimaryPart and model.PrimaryPart.Position or (part and part.Position)
                                        
                                        if modelPosition then
                                            local distance = (humanoidRootPart.Position - modelPosition).Magnitude
                                            if distance < closestDistance then
                                                closestDistance = distance
                                                closestModel = model
                                            end
                                        end
                                    end
                                    
                                    if closestModel then
                                        local hitbox = closestModel:FindFirstChild("Hitbox", true)
                                        if hitbox and hitbox:IsA("BasePart") then
                                            local screenPos, onScreen = Camera:WorldToScreenPoint(hitbox.Position)
                                            if onScreen then
                                                VIM:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, true, game, 1)
                                                task.wait(0.01)
                                                VIM:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, false, game, 1)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.03)
                end
            end)
        else
            WindUI:Notify({
                Title = "Auto Button Mash Disabled",
                Content = "Stopped button mashing",
            })
        end
    end
})

