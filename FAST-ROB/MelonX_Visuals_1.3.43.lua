-- MELON X 1.3.43 — LocalScript for StarterPlayerScripts
local Players = game:GetService('Players')
local Lighting = game:GetService('Lighting')
local TweenService = game:GetService('TweenService')
local UIS = game:GetService('UserInputService')
local parent = Players.LocalPlayer:WaitForChild('PlayerGui')
local old = parent:FindFirstChild('MelonXVisuals')
if old then old:Destroy() end
local function new(class, p, props)
 local o = Instance.new(class)
 for k,v in pairs(props) do o[k] = v end
 o.Parent = p
 return o
end
local function round(o,r) new('UICorner',o,{CornerRadius=UDim.new(0,r)}) end
local gui = new('ScreenGui',parent,{Name='MelonXVisuals',ResetOnSpawn=false})
local panel = new('Frame',gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(.85,0,0,340),BackgroundColor3=Color3.fromRGB(22,17,32),ClipsDescendants=true})
new('UISizeConstraint',panel,{MaxSize=Vector2.new(480,340)})
round(panel,16)
local function label(class,p,txt,pos,size)
 local o=new(class,p,{Text=txt,Position=pos,Size=size,Font=Enum.Font.GothamMedium,TextSize=15,TextColor3=Color3.fromRGB(234,225,248),BackgroundTransparency=1})
 return o
end
local title=label('TextLabel',panel,'M E L O N  X   /   VISUALS',UDim2.fromOffset(16,10),UDim2.new(1,-32,0,38))
title.TextColor3=Color3.fromRGB(190,145,255)
local search=label('TextBox',panel,'',UDim2.fromOffset(16,56),UDim2.new(1,-32,0,38))
search.PlaceholderText='Search presets...'; search.ClearTextOnFocus=false; search.BackgroundTransparency=0; search.BackgroundColor3=Color3.fromRGB(39,30,53); round(search,10)
local list=new('ScrollingFrame',panel,{Position=UDim2.fromOffset(16,106),Size=UDim2.new(1,-32,1,-120),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y})
new('UIListLayout',list,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
local presets={
 {'Purple Night',Color3.fromRGB(185,150,255),-.08,.18,-.12},
 {'Arctic',Color3.fromRGB(190,225,255),.06,.12,-.25},
 {'Crimson Sunset',Color3.fromRGB(255,175,145),.02,.2,.08},
 {'Cinematic',Color3.fromRGB(235,222,205),-.04,.24,-.35},
}
local effect=new('ColorCorrectionEffect',Lighting,{Name='MelonXLocalColor',Enabled=false})
local tween
local function stop(t)
 if t then t:Cancel(); t:Destroy() end
end
local buttons={}
local function add(name,callback)
 local b=label('TextButton',list,name,UDim2.new(),UDim2.new(1,-5,0,40))
 b.BackgroundTransparency=0; b.BackgroundColor3=Color3.fromRGB(48,35,67); b.LayoutOrder=#buttons+1; round(b,9)
 b.Activated:Connect(callback); table.insert(buttons,{button=b,key=string.lower(name)})
end
for _,p in ipairs(presets) do
 add(p[1],function()
  stop(tween); tween=nil
  effect.Enabled=true
  tween=TweenService:Create(effect,TweenInfo.new(.35),{TintColor=p[2],Brightness=p[3],Contrast=p[4],Saturation=p[5]}); tween:Play()
 end)
end
add('Reset visuals',function() stop(tween); tween=nil effect.Enabled=false end)
local lastQuery
search:GetPropertyChangedSignal('Text'):Connect(function()
 local q=string.lower(search.Text)
 if q==lastQuery then return end
 lastQuery=q
 for _,entry in ipairs(buttons) do
  local visible=string.find(entry.key,q,1,true)~=nil
  if entry.button.Visible~=visible then entry.button.Visible=visible end
 end
 list.CanvasPosition=Vector2.zero
end)
local scale=new('UIScale',panel,{Scale=1})
local animation
local opened=true
local function toggle()
 opened=not opened
 stop(animation); animation=nil
 if opened then panel.Visible=true end
 animation=TweenService:Create(scale,TweenInfo.new(.2,Enum.EasingStyle.Quad),{Scale=opened and 1 or .01})
 local current=animation
 current.Completed:Once(function(state)
  if animation==current and state==Enum.PlaybackState.Completed then
   animation=nil
   if not opened then panel.Visible=false end
   current:Destroy()
  end
 end)
 current:Play()
end
local mini=label('TextButton',gui,'MELON X',UDim2.new(.5,-60,0,8),UDim2.fromOffset(120,30)); mini.BackgroundTransparency=0; mini.BackgroundColor3=Color3.fromRGB(48,35,67); round(mini,10); mini.Activated:Connect(toggle)
local connection=UIS.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.RightShift then toggle() end end)
gui.Destroying:Connect(function() connection:Disconnect(); stop(tween); tween=nil; stop(animation); animation=nil; effect:Destroy() end)
