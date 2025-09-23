-- AtomixLib v1.0 - Executor Ready

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local AtomixLib = {}
AtomixLib.__index = AtomixLib

-- Tema padrão (verde claro/fundo preto)
AtomixLib.Theme = {
    MainColor = Color3.fromRGB(100,255,150),
    BackgroundColor = Color3.fromRGB(0,0,0),
    TextColor = Color3.fromRGB(240,240,240),
    AccentColor = Color3.fromRGB(30,30,30)
}

-- Utils
local function makeLabel(parent, props)
    local lbl = Instance.new("TextLabel")
    lbl.Size = props.size or UDim2.new(1,0,0,20)
    lbl.Position = props.pos or UDim2.new(0,0,0,0)
    lbl.BackgroundTransparency = props.bgTrans or 1
    lbl.Text = props.text or ""
    lbl.TextColor3 = props.textColor or AtomixLib.Theme.TextColor
    lbl.Font = props.font or Enum.Font.SourceSans
    lbl.TextSize = props.textSize or 16
    lbl.TextXAlignment = props.alignX or Enum.TextXAlignment.Left
    lbl.TextYAlignment = props.alignY or Enum.TextYAlignment.Center
    lbl.Parent = parent
    return lbl
end

-- Cria janela principal
function AtomixLib:CreateMain(title)
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AtomixMakerGUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = player:WaitForChild("PlayerGui")

    local Window = Instance.new("Frame")
    Window.Name = "AtomixMakerWindow"
    Window.Size = UDim2.new(0, 500, 0, 350)
    Window.Position = UDim2.new(0.5, -250, 0.5, -175)
    Window.BackgroundColor3 = self.Theme.MainColor
    Window.BorderSizePixel = 0
    Window.Parent = ScreenGui

    -- Barra de título
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1,0,0,30)
    TitleBar.Position = UDim2.new(0,0,0,0)
    TitleBar.BackgroundColor3 = self.Theme.BackgroundColor
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = Window

    local TitleLabel = makeLabel(TitleBar,{
        size=UDim2.new(1,-10,1,0),
        pos=UDim2.new(0,5,0,0),
        text=title or "AtomixMaker Window",
        textSize=18,
        font=Enum.Font.SourceSansBold,
        alignX=Enum.TextXAlignment.Left
    })

    -- Fechar botão
    local CloseButton = Instance.new("TextButton")
    CloseButton.Size = UDim2.new(0,30,0,20)
    CloseButton.Position = UDim2.new(1,-35,0.5,-10)
    CloseButton.BackgroundColor3 = Color3.fromRGB(200,80,80)
    CloseButton.BorderSizePixel = 0
    CloseButton.Text = "X"
    CloseButton.Font = Enum.Font.SourceSansBold
    CloseButton.TextSize = 16
    CloseButton.Parent = TitleBar

    CloseButton.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    -- Draggable
    local dragging, dragInput, dragStart, startPos = false,nil,nil,nil
    local function update(input)
        local delta = input.Position - dragStart
        Window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = Window.Position
            input.Changed:Connect(function()
                if input.UserInputState==Enum.UserInputState.End then dragging=false end
            end)
        end
    end)
    TitleBar.InputChanged:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseMovement then
            dragInput=input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input==dragInput and dragging then update(input) end
    end)

    -- Estrutura para tabs
    local TabsFolder = Instance.new("Folder")
    TabsFolder.Name = "Tabs"
    TabsFolder.Parent = Window

    local windowObj = {}

    function windowObj:NewTab(tabName)
        local Tab = {}
        Tab.Name = tabName
        Tab.Sections = {}

        -- Frame para esta tab
        local TabFrame = Instance.new("Frame")
        TabFrame.Size = UDim2.new(1,0,1,-30)
        TabFrame.Position = UDim2.new(0,0,0,30)
        TabFrame.BackgroundTransparency = 1
        TabFrame.Visible = true
        TabFrame.Parent = Window

        -- Criar seção
        function Tab:NewSection(sectionName)
            local Sec = {}
            Sec.Name = sectionName

            local SecFrame = Instance.new("Frame")
            SecFrame.Size = UDim2.new(1,-20,0,100)
            SecFrame.Position = UDim2.new(0,10,0,30 + (#Tab.Sections*110))
            SecFrame.BackgroundColor3 = AtomixLib.Theme.AccentColor
            SecFrame.BorderSizePixel = 0
            SecFrame.Parent = TabFrame

            makeLabel(SecFrame,{text=sectionName, size=UDim2.new(1,0,0,20), textSize=16})

            -- Botão
            function Sec:NewButton(text, callback)
                local Btn = Instance.new("TextButton")
                Btn.Size = UDim2.new(0.9,0,0,30)
                Btn.Position = UDim2.new(0.05,0,0,30 + (#SecFrame:GetChildren()*35))
                Btn.BackgroundColor3 = Color3.fromRGB(200,200,200)
                Btn.Text = text
                Btn.Parent = SecFrame
                Btn.MouseButton1Click:Connect(function()
                    if callback then pcall(callback) end
                end)
            end

            -- Toggle
            function Sec:NewToggle(text, callback)
                local Tog = Instance.new("TextButton")
                Tog.Size = UDim2.new(0.9,0,0,30)
                Tog.Position = UDim2.new(0.05,0,0,30 + (#SecFrame:GetChildren()*35))
                Tog.BackgroundColor3 = Color3.fromRGB(150,150,150)
                Tog.Text = text.." [OFF]"
                Tog.Parent = SecFrame
                local state = false
                Tog.MouseButton1Click:Connect(function()
                    state = not state
                    Tog.Text = text.." ["..(state and "ON" or "OFF").."]"
                    if callback then pcall(callback,state) end
                end)
            end

            -- Label
            function Sec:NewLabel(text)
                makeLabel(SecFrame,{text=text, size=UDim2.new(1,0,0,20), pos=UDim2.new(0,0,0,30 + (#SecFrame:GetChildren()*25))})
            end

            -- TextBox
            function Sec:NewTextBox(placeholder,default,callback)
                local Box = Instance.new("TextBox")
                Box.Size = UDim2.new(0.9,0,0,30)
                Box.Position = UDim2.new(0.05,0,0,30 + (#SecFrame:GetChildren()*35))
                Box.PlaceholderText = placeholder or ""
                Box.Text = default or ""
                Box.Parent = SecFrame
                Box.FocusLost:Connect(function(enterPressed)
                    if callback then pcall(callback, Box.Text) end
                end)
            end

            -- Dropdown (simples)
            function Sec:NewDropdown(text, options, callback)
                local Drop = Instance.new("TextButton")
                Drop.Size = UDim2.new(0.9,0,0,30)
                Drop.Position = UDim2.new(0.05,0,0,30 + (#SecFrame:GetChildren()*35))
                Drop.BackgroundColor3 = Color3.fromRGB(180,180,180)
                Drop.Text = text.." ▼"
                Drop.Parent = SecFrame

                local open = false
                local OptionFrame = Instance.new("Frame")
                OptionFrame.Size = UDim2.new(1,0,0,#options*30)
                OptionFrame.Position = UDim2.new(0,0,1,0)
                OptionFrame.BackgroundColor3 = Color3.fromRGB(220,220,220)
                OptionFrame.Visible = false
                OptionFrame.Parent = Drop

                for i,opt in ipairs(options) do
                    local Btn = Instance.new("TextButton")
                    Btn.Size = UDim2.new(1,0,0,30)
                    Btn.Position = UDim2.new(0,0,0,(i-1)*30)
                    Btn.BackgroundColor3 = Color3.fromRGB(200,200,200)
                    Btn.Text = opt
                    Btn.Parent = OptionFrame
                    Btn.MouseButton1Click:Connect(function()
                        Drop.Text = text.." ("..opt..")"
                        if callback then pcall(callback,opt) end
                        OptionFrame.Visible = false
                        open = false
                    end)
                end

                Drop.MouseButton1Click:Connect(function()
                    open = not open
                    OptionFrame.Visible = open
                end)
            end

            -- Tutorial (ID placeholder)
            function Sec:NewTutorial(id)
                local Img = Instance.new("ImageLabel")
                Img.Size = UDim2.new(0.9,0,0,80)
                Img.Position = UDim2.new(0.05,0,0,30 + (#SecFrame:GetChildren()*85))
                Img.BackgroundTransparency = 1
                Img.Image = "rbxassetid://"..tostring(id or 0)
                Img.Parent = SecFrame
            end

            table.insert(Tab.Sections, Sec)
            return Sec
        end

        table.insert(self.TabsFolder or {}, Tab)
        return Tab
    end

    return windowObj
end

return AtomixLib
