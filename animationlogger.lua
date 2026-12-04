-- https://github.com/luarsky/animationlogger

--[[

https://github.com/luarsky
Inspired by https://github.com/EdgeIY
Credits to FirTheDeveloper (hi oblom lol) & LorekeeperZinnia for DEX Serializer

Continue scanning for other rigs doesn't work in games with Server Authority

]]

if not game:IsLoaded() then
	game.Loaded:Wait()
	task.wait(.5)
end

const Players = game:GetService('Players')
const RunService = game:GetService('RunService')
const StarterGui = game:GetService('StarterGui')
const TweenService = game:GetService('TweenService')
const MarketplaceService = game:GetService('MarketplaceService')
const Debris = game:GetService('Debris')
const KeyframeSequenceProvider = game:GetService('KeyframeSequenceProvider')

const owner = Players.LocalPlayer
const mouse = owner:GetMouse()
const inStudio = RunService:IsStudio()
const interface = inStudio and owner.PlayerGui or game:GetService('CoreGui')

const COLORS = {white=Color3.fromHex('ffffff'),grey=Color3.fromHex('3d3d3d'),darkGrey=Color3.fromHex('282828'),darkMidGrey=Color3.fromHex('323232'),lightGrey=Color3.fromHex('717171'),green=Color3.fromHex('00aa00'),blue=Color3.fromHex('30b4fc')}
const FONT = 'SourceSans'
const EASING_STYLE,EASING_DIRECTION = Enum.EasingStyle.Quad,Enum.EasingDirection.Out
const SCROLL_BAR_IMAGE = Content.fromUri('rbxasset://textures/blackBkg_square.png')
const ANIMATION_IMAGES = {white=Content.fromAssetId(131006790482868),blue=Content.fromAssetId(88461527259893),copy=Content.fromAssetId(95824232753392)}

do -- globals
	const function missing(class,global)
		return typeof(global) == class and global
	end
	clipboard = missing('function',setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set))
end

const function createInstance(class,properties)
	const instance = Instance.new(class)
	for i,v in properties do
		if i ~= 'Parent' then instance[i] = v end
	end
	--if const parent = properties.Parent then instance.Parent = parent end
	const parent = properties.Parent
	if parent then instance.Parent = parent end
	return instance
end

const function killConnection(connection:RBXScriptConnection?)
	if connection and connection.Connected then connection:Disconnect() end
end

const function killThread(thread:thread?)
	if thread and coroutine.status(thread) ~= 'dead' then task.cancel(thread) end
end

do -- notifies
	const ICONS = {white='131006790482868',blue='88461527259893',highlight='82037184356961'}
	function notify(title,text,icon)
		StarterGui:SetCore('SendNotification',{Title=title,Text=text,Icon=`rbxassetid://{ICONS[icon]}`,Duration=5}) -- why doesn't work with Content?
	end
end

if inStudio then
	notify('Serializer',"Unable to load in Studio",'blue')
else
	const loadingStatus,loadingError = pcall(function()
		Serializer = loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/refs/heads/main/misc/serializer.lua"))()
	end)
	Serializer = loadingStatus and Serializer or nil
	if loadingStatus and Serializer then
		serializerStatus,serializerError = Serializer.Init()
		--if const check = serializerStatus and 'Successfully initiated' or (serializerError and not serializerStatus) and serializerError or nil then notify('Serializer',check,'blue') end
		const check = serializerStatus and 'Successfully initiated' or (serializerError and not serializerStatus) and serializerError or nil
		if check then notify('Serializer',check,'blue') end
	elseif loadingError and not loadingStatus then
		error('Serializer loading failed:',loadingError)
	end
end

do -- reload AL
	const AL:ScreenGui? = if inStudio then _G.AL else getgenv().AL -- Imagine it doesn't work with and or ternary
	if AL then AL:Destroy() end
end

const AL:ScreenGui = createInstance('ScreenGui',{Parent=interface,Name='AL',ClipToDeviceSafeArea=false,DisplayOrder=999999999,IgnoreGuiInset=true,ResetOnSpawn=false,ZIndexBehavior='Sibling'})
if inStudio then _G.AL = AL else getgenv().AL = AL end
const mainFrame:Frame = createInstance('Frame',{Parent=AL,AnchorPoint=Vector2.one/2,Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(360,260),BackgroundTransparency=1})
const mainTitleFrame:Frame = createInstance('Frame',{Parent=mainFrame,Name='Title',AnchorPoint=Vector2.xAxis,Position=UDim2.fromScale(1,0),Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.darkGrey,BorderSizePixel=0})
const mainTitleDragDetector:UIDragDetector = createInstance('UIDragDetector',{Parent=mainTitleFrame,DragStyle='Scriptable'})
const mainTitleCanvasGroup:CanvasGroup = createInstance('CanvasGroup',{Parent=mainTitleFrame,Size=UDim2.new(0,360,1,0),BackgroundTransparency=1})
const alClose:TextButton = createInstance('TextButton',{Parent=mainTitleCanvasGroup,Name='Close',AnchorPoint=Vector2.xAxis,Position=UDim2.fromScale(1,0),Size=UDim2.new(0,20,1,0),BackgroundColor3=COLORS.darkGrey,BorderSizePixel=0,Text='X',Font=FONT,TextSize=14,TextColor3=COLORS.white})
const alColExp:TextButton = createInstance('TextButton',{Parent=mainTitleCanvasGroup,Name='ColExp',AnchorPoint=Vector2.xAxis,Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,1,0),BackgroundColor3=COLORS.darkGrey,BorderSizePixel=0,Text='_',Font=FONT,TextSize=14,TextColor3=COLORS.white})
const mainTitle:TextLabel = createInstance('TextLabel',{Parent=mainTitleCanvasGroup,Name='Title',Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="Luarsky's Animation Logger",Font=FONT,TextSize=14,TextColor3=COLORS.white})
const contentFrame:CanvasGroup = createInstance('CanvasGroup',{Parent=mainFrame,Name='ContentFrame',Position=UDim2.fromOffset(0,20),Size=UDim2.new(1,0,0,240),BackgroundColor3=COLORS.grey,BorderSizePixel=0})
const logs:ScrollingFrame = createInstance('ScrollingFrame',{Parent=contentFrame,Name='Logs',AnchorPoint=Vector2.xAxis,Position=UDim2.new(1,-5,0,5),Size=UDim2.fromOffset(265,230),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,BottomImageContent=SCROLL_BAR_IMAGE,MidImageContent=SCROLL_BAR_IMAGE,TopImageContent=SCROLL_BAR_IMAGE,AutomaticCanvasSize='Y',CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=10,ScrollingDirection='Y',VerticalScrollBarPosition='Left'})
createInstance('UIListLayout',{Parent=logs,SortOrder='LayoutOrder',HorizontalAlignment='Right'})
const mainOptions:Frame = createInstance('Frame',{Parent=contentFrame,Name='Options',Position=UDim2.fromOffset(5,5),Size=UDim2.fromOffset(80,230),BackgroundTransparency=1})
createInstance('UIListLayout',{Parent=mainOptions})
const settingsFrame:Frame = createInstance('Frame',{Parent=mainOptions,Name='1_Settings',Size=UDim2.fromScale(1,0),AutomaticSize='Y',BackgroundTransparency=1})
createInstance('UIListLayout',{Parent=settingsFrame,Padding=UDim.new(0,1)})
createInstance('TextLabel',{Parent=settingsFrame,Name='1_Title',Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Text='Settings:',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const saveSelected:TextButton = createInstance('TextButton',{Parent=settingsFrame,Name='2_SaveSelected',Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='Save Selected',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const saveAll:TextButton = createInstance('TextButton',{Parent=settingsFrame,Name='3_SaveAll',Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='Save All',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const clrSelected:TextButton = createInstance('TextButton',{Parent=settingsFrame,Name='4_ClrSelected',Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='Clr Selected',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const clrUnselected:TextButton = createInstance('TextButton',{Parent=settingsFrame,Name='5_ClrUnselected',Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='Clr Unselected',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const scanFrame:Frame = createInstance('Frame',{Parent=mainOptions,Name='2_Scan',Size=UDim2.fromScale(1,0),AutomaticSize='Y',BackgroundTransparency=1})
createInstance('UIListLayout',{Parent=scanFrame,Padding=UDim.new(0,1)})
createInstance('TextLabel',{Parent=scanFrame,Name='1_Title',Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Text='Scan:',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const scanYourself:TextButton = createInstance('TextButton',{Parent=scanFrame,Name='2_Yourself',Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='Yourself',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const scanPlayers:TextButton = createInstance('TextButton',{Parent=scanFrame,Name='3_Players',Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='Players',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const scanLighlighted:TextButton = createInstance('TextButton',{Parent=scanFrame,Name='4_Highlighted',Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='Highlighted',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const autoScan:TextButton = createInstance('TextButton',{Parent=scanFrame,Name='5_AutoScan',Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='Auto Scan',Font=FONT,TextColor3=COLORS.white,TextSize=14})
const misc:Frame = createInstance('Frame',{Parent=contentFrame,Name='Misc',AnchorPoint=Vector2.xAxis,Position=UDim2.new(1,-5,0,5),Size=UDim2.fromOffset(265,230),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Visible=false})
const miscClose:TextButton = createInstance('TextButton',{Parent=misc,Name='Close',AnchorPoint=Vector2.xAxis,Position=UDim2.fromScale(1,0),Size=UDim2.fromOffset(20,20),BackgroundColor3=COLORS.lightGrey,BorderSizePixel=0,Text='X',TextColor3=COLORS.white,Font=FONT,TextSize=14})
const miscInfo:Frame = createInstance('Frame',{Parent=misc,Name='Info',Position=UDim2.fromOffset(5,3),Size=UDim2.new(1,-25,0,0),BackgroundTransparency=1,AutomaticSize='Y'})
createInstance('UIListLayout',{Parent=miscInfo})
do
	const function createMiscInfoOption(name,content)
		content = tostring(content)
		const option:Frame = createInstance('Frame',{Parent=miscInfo,Name=`{name == 'Name' and 1 or name == 'Path' and 2 or 3}_{name}`,BackgroundTransparency=1,Size=UDim2.new(1,0,0,20)})
		const listLayout:UIListLayout = createInstance('UIListLayout',{Parent=option,Padding=UDim.new(0,1),FillDirection='Horizontal'})
		createInstance('TextLabel',{Parent=option,Name='1_Title',Size=UDim2.fromScale(0,1),BackgroundTransparency=1,AutomaticSize='X',Text=`{name}:`,TextColor3=COLORS.white,Font=FONT,TextSize=14})
		const copy:TextButton = createInstance('TextButton',{Parent=option,Name='2_Copy',Size=UDim2.new(0,20,1,0),BackgroundTransparency=1,Text=''})
		createInstance('ImageLabel',{Parent=copy,AnchorPoint=Vector2.one/2,Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.75,.75),BackgroundTransparency=1,ImageContent=ANIMATION_IMAGES.copy})
		const contentScrollingFrame:ScrollingFrame = createInstance('ScrollingFrame',{Parent=option,Name='3_Content',Size=UDim2.new(0,option.AbsoluteSize.X-listLayout.AbsoluteContentSize.X-2,1,0),BackgroundTransparency=1,ClipsDescendants=true,AutomaticCanvasSize='X',ScrollBarThickness=0,ScrollingDirection='X'})
		const contentLabel:TextLabel = createInstance('TextLabel',{Parent=contentScrollingFrame,Size=UDim2.fromScale(0,1),BackgroundTransparency=1,AutomaticSize='X',Text=content,TextColor3=COLORS.white,Font=FONT,TextSize=14})
		const function onActivated()
			if not clipboard then notify('Animation Logger',"Can't copy to clipboard (missing setclipboard)",'white') return end
			clipboard(contentLabel.Text)
			notify('Animation Logger','Copied to clipboard','blue')
		end
		copy.Activated:Connect(onActivated)
		return contentLabel
	end
	miscInfoName = createMiscInfoOption('Name','Animation name')
	miscInfoPath = createMiscInfoOption('Path','Animation path')
	miscInfoId = createMiscInfoOption('ID','Animation id')
end
createInstance('TextLabel',{Parent=miscInfo,Name='Tip',Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Text='Scroll to view full content*',TextColor3=COLORS.white,Font=FONT,TextSize=14,TextTransparency=.5,TextXAlignment='Left'})
const miscSettings:Frame = createInstance('Frame',{Parent=misc,Name='Settings',AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-5),Size=UDim2.new(1,-10,0,135),BackgroundTransparency=1})
const miscSettingsControls:Frame = createInstance('Frame',{Parent=miscSettings,Name='Controls',AnchorPoint=Vector2.one/2,Position=UDim2.new(.5,0,.5,-40),Size=UDim2.new(1,0,0,25),BackgroundTransparency=1})
createInstance('UIListLayout',{Parent=miscSettingsControls,Padding=UDim.new(0,10),FillDirection='Horizontal',HorizontalAlignment='Center',VerticalAlignment='Center'})
const playAnimation:TextButton = createInstance('TextButton',{Parent=miscSettingsControls,Name='1_Play',Size=UDim2.new(0,75,1,0),BackgroundColor3=COLORS.grey,BorderSizePixel=0,Text='Play',TextColor3=COLORS.white,Font=FONT,TextSize=14})
const pauseAnimation:TextButton = createInstance('TextButton',{Parent=miscSettingsControls,Name='2_Pause',Size=UDim2.new(0,75,1,0),BackgroundColor3=COLORS.grey,BorderSizePixel=0,Text='Pause',TextColor3=COLORS.white,Font=FONT,TextSize=14})
const stopAnimation:TextButton = createInstance('TextButton',{Parent=miscSettingsControls,Name='3_Stop',Size=UDim2.new(0,75,1,0),BackgroundColor3=COLORS.grey,BorderSizePixel=0,Text='Stop',TextColor3=COLORS.white,Font=FONT,TextSize=14})
const miscSliders:Frame = createInstance('Frame',{Parent=miscSettings,Name='Sliders',AnchorPoint=Vector2.one/2,Position=UDim2.new(.5,0,.5,17),Size=UDim2.fromOffset(224,0),BackgroundTransparency=1,AutomaticSize='Y'})
createInstance('UIListLayout',{Parent=miscSliders,HorizontalAlignment='Center',VerticalAlignment='Center'})
const speedSliderFrame:Frame = createInstance('Frame',{Parent=miscSliders,Name='1_Speed',Size=UDim2.new(1,0,0,40),BackgroundTransparency=1})
createInstance('TextLabel',{Parent=speedSliderFrame,Name='Title',Position=UDim2.fromOffset(0,3),Size=UDim2.fromOffset(0,20),BackgroundTransparency=1,AutomaticSize='X',Text='Speed',TextColor3=COLORS.white,TextSize=14,Font=FONT})
const speedSliderCounter:TextLabel = createInstance('TextLabel',{Parent=speedSliderFrame,Name='Counter',AnchorPoint=Vector2.xAxis,Position=UDim2.new(1,0,0,3),Size=UDim2.fromOffset(0,20),BackgroundTransparency=1,AutomaticSize='X',Text='1x',TextColor3=COLORS.white,TextSize=14,Font=FONT})
const speedSliderBar:Frame = createInstance('Frame',{Parent=speedSliderFrame,Name='Bar',AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,1),Size=UDim2.new(1,0,0,14),BackgroundColor3=COLORS.grey,BorderSizePixel=0})
const speedSlider:Frame = createInstance('Frame',{Parent=speedSliderBar,Name='Slider',AnchorPoint=Vector2.one/2,Position=UDim2.fromScale(.5,.5),Size=UDim2.new(0,14,1,0),BackgroundColor3=COLORS.darkGrey,BorderSizePixel=0})
const speedSliderDragDetector:UIDragDetector = createInstance('UIDragDetector',{Parent=speedSlider,BoundingUI=speedSliderBar,DragStyle='TranslateLine',ReferenceUIInstance=speedSliderBar,UIDragSpeedAxisMapping='XX'})
const timeSliderFrame:Frame = createInstance('Frame',{Parent=miscSliders,Name='Two_Time',Size=UDim2.new(1,0,0,40),BackgroundTransparency=1}) -- THIS IS WHERE TWO TIME FROM!
createInstance('TextLabel',{Parent=timeSliderFrame,Name='Title',Position=UDim2.fromOffset(0,3),Size=UDim2.fromOffset(0,20),BackgroundTransparency=1,AutomaticSize='X',Text='Time',TextColor3=COLORS.white,TextSize=14,Font=FONT})
const timeSliderCounter:TextLabel = createInstance('TextLabel',{Parent=timeSliderFrame,Name='Counter',AnchorPoint=Vector2.xAxis,Position=UDim2.new(1,0,0,3),Size=UDim2.fromOffset(0,20),BackgroundTransparency=1,AutomaticSize='X',Text='0s',TextColor3=COLORS.white,TextSize=14,Font=FONT})
const timeSliderBar:Frame = createInstance('Frame',{Parent=timeSliderFrame,Name='Bar',AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,1),Size=UDim2.new(1,0,0,14),BackgroundColor3=COLORS.grey,BorderSizePixel=0})
const timeSlider:Frame = createInstance('Frame',{Parent=timeSliderBar,Name='Slider',AnchorPoint=Vector2.one/2,Position=UDim2.new(0,7,.5,0),Size=UDim2.new(0,14,1,0),BackgroundColor3=COLORS.darkGrey,BorderSizePixel=0})
const timeSliderDragDetector:UIDragDetector = createInstance('UIDragDetector',{Parent=timeSlider,BoundingUI=timeSliderBar,DragStyle='TranslateLine',ReferenceUIInstance=timeSliderBar,UIDragSpeedAxisMapping='XX'})

do -- drag AL
	local lastInputPosition
	const function onDragStart(inputPosition)
		lastInputPosition = inputPosition
	end
	mainTitleDragDetector.DragStart:Connect(onDragStart)
	const function onDragContinue(inputPosition)
		const inputDelta:Vector2 = inputPosition-lastInputPosition
		lastInputPosition = inputPosition
		const currentPosition = mainFrame.Position
		mainFrame.Position = UDim2.new(currentPosition.X.Scale,currentPosition.X.Offset+inputDelta.X,currentPosition.Y.Scale,currentPosition.Y.Offset+inputDelta.Y)
	end
	mainTitleDragDetector.DragContinue:Connect(onDragContinue)
end

do -- collapse & expand AL
	local closed,opened = false,true
	const function colexp()
		opened = not opened
		TweenService:Create(contentFrame,TweenInfo.new(.5,EASING_STYLE,EASING_DIRECTION),{Size=UDim2.new(1,0,0,(opened and not closed) and 240 or 0)}):Play()
	end
	alColExp.Activated:Connect(colexp)
	const function onActivated()
		closed = true
		colexp()
		task.wait(.5)
		TweenService:Create(mainTitleCanvasGroup,TweenInfo.new(.15,EASING_STYLE,EASING_DIRECTION),{GroupTransparency=1}):Play()
		task.wait(.15)
		TweenService:Create(mainTitleFrame,TweenInfo.new(.5,EASING_STYLE,EASING_DIRECTION),{Size=UDim2.new(0,0,0,20)}):Play()
		task.wait(.5)
		AL:Destroy()
		if inStudio then _G.AL = nil else getgenv().AL = nil end
	end
	alClose.Activated:Once(onActivated)
end

do -- misc
	local paused = false
	local speed = 1
	const function getAnimationInstance()
		const character = owner.Character
		const humanoid = character and character:WaitForChild('Humanoid')
		const animator = humanoid and humanoid:WaitForChild('Animator')
		return animator or humanoid
	end
	const function stopAnimationTrack()
		const animationInstance = getAnimationInstance()
		if not animationInstance then return end
		paused = false
		pauseAnimation.Text = 'Pause'
		timeSliderDragDetector.Enabled = false
		--if const animationTrack = animationInstance:GetTrackByAnimationId(`rbxassetid://{miscInfoId.Text}`) then animationTrack:Stop() end
		const animationTrack = animationInstance:GetTrackByAnimationId(`rbxassetid://{miscInfoId.Text}`)
		if animationTrack then animationTrack:Stop() end
		task.wait()
		timeSlider.Position = UDim2.new(0,7,.5,0)
		timeSliderCounter.Text = '0s'
	end
	do -- close
		const function onActivated()
			stopAnimationTrack()
			misc.Visible = false
			miscInfoName.Text = ''
			miscInfoPath.Text = ''
			miscInfoId.Text = ''
			logs.Visible = true
		end
		miscClose.Activated:Connect(onActivated)
	end
	do -- play
		const function onActivated()
			const animationInstance = getAnimationInstance()
			if not animationInstance then return end
			const animationUri = `rbxassetid://{miscInfoId.Text}`
			local animationTrack:AnimationTrack? = animationInstance:GetTrackByAnimationId(animationUri)
			if not animationTrack then
				const animation:Animation = createInstance('Animation',{AnimationId=animationUri})
				animationTrack = animationInstance:LoadAnimation(animation)
			end
			paused = false
			animationTrack.Looped = true
			animationTrack.Priority = 'Action4'
			animationTrack:Play(.1,10,speed)
			pauseAnimation.Text = 'Pause'
			timeSliderDragDetector.Enabled = false
		end
		playAnimation.Activated:Connect(onActivated)
	end
	do -- pause
		const function onActivated()
			const animationInstance = getAnimationInstance()
			if not animationInstance then return end
			const animationTrack:AnimationTrack? = animationInstance:GetTrackByAnimationId(`rbxassetid://{miscInfoId.Text}`)
			if not animationTrack or not animationTrack.IsPlaying then return end
			paused = not paused
			pauseAnimation.Text = paused and 'Resume' or 'Pause'
			timeSliderDragDetector.Enabled = paused
			animationTrack:AdjustSpeed(paused and 0 or speed)
		end
		pauseAnimation.Activated:Connect(onActivated)
	end
	stopAnimation.Activated:Connect(stopAnimationTrack) -- stop
	owner.CharacterAdded:Connect(stopAnimationTrack) -- reset
	do -- speed slider
		const available = speedSliderBar.AbsoluteSize.X/2-speedSlider.AbsoluteSize.X/2
		const function onDragContinue()
			speed = math.floor((1+speedSlider.Position.X.Offset/available)*100)/100
			speedSliderCounter.Text = `{speed}x`
			timeSliderDragDetector.Enabled = speed ~= 0 and paused
			if paused then return end
			--[[if const animationInstance = getAnimationInstance() then
				if const animationTrack = animationInstance:GetTrackByAnimationId(`rbxassetid://{miscInfoId.Text}`) then animationTrack:AdjustSpeed(speed) end
			end]]
			const animationInstance = getAnimationInstance()
			if not animationInstance then return end
			const animationTrack:AnimationTrack? = animationInstance:GetTrackByAnimationId(`rbxassetid://{miscInfoId.Text}`)
			if animationTrack then animationTrack:AdjustSpeed(speed) end
		end
		speedSliderDragDetector.DragContinue:Connect(onDragContinue)
	end
	do -- time slider
		const available = timeSliderBar.AbsoluteSize.X-timeSlider.AbsoluteSize.X
		const halfSliderSizeX = timeSlider.AbsoluteSize.X/2
		const function onPreRender() -- maybe replace on BindToSimulation sometime
			if paused then return end
			const animationInstance = getAnimationInstance()
			const animationTrack:AnimationTrack? = animationInstance and animationInstance:GetTrackByAnimationId(`rbxassetid://{miscInfoId.Text}`)
			if not animationTrack or not animationTrack.IsPlaying then return end
			const timePosition = animationTrack.TimePosition
			timeSliderCounter.Text = `{math.floor(timePosition*100)/100}s`
			const offset = timePosition/animationTrack.Length*available+halfSliderSizeX
			timeSlider.Position = UDim2.new(0,offset,.5,0)
		end
		RunService.PreRender:Connect(onPreRender)
		const function onDragContinue()
			if not paused then return end
			const animationInstance = getAnimationInstance()
			const animationTrack:AnimationTrack? = animationInstance and animationInstance:GetTrackByAnimationId(`rbxassetid://{miscInfoId.Text}`)
			if not animationTrack then return end
			const Time = math.floor(animationTrack.Length*(timeSlider.Position.X.Offset-halfSliderSizeX)/available/speed*100)/100
			timeSliderCounter.Text = `{Time}s`
			animationTrack.TimePosition = Time
		end
		timeSliderDragDetector.DragContinue:Connect(onDragContinue)
	end
end

do -- animation infos
	const loadedAnimations = {}
	const IGNORE_ANIMATIONS = { -- default R6 & R15 rig animations
		180435571,180435792,180426354,125750702,180436148,180436334,178130996,182393478,129967390,129967478,128777973,128853357,182435998,182491037,182491065,182436842,182491248,182491277,182436935,182491368,182491423,129423131,129423030,
		507766388,507766951,507766666,507777826,507767714,507784897,507785072,507765000,507767968,507765644,2506281703,507768375,522635514,522638767,507770239,507770453,507771019,507771955,507772104,507776043,507776720,507776879,507777268,507777451,507777623,507770818,507770677	
	}
	const function addAnimationInfo(animationTrack:AnimationTrack)
		const animation = animationTrack.Animation
		const animationUri = animation.AnimationId
		const animationId = tonumber(animationUri:match('%d+'))
		if not animationId or table.find(loadedAnimations,animationUri) or table.find(IGNORE_ANIMATIONS,animationId) then return end
		table.insert(loadedAnimations,animationUri)
		const success1,animationInfo = pcall(MarketplaceService.GetProductInfoAsync,MarketplaceService,animationId,'Asset')
		if not success1 then table.remove(loadedAnimations,table.find(loadedAnimations,animationUri)) return end
		const animationModel:Model = createInstance('Model',{Name=`{animationId} animation`})
		if serializerStatus then
			const success2,keyframes = pcall(KeyframeSequenceProvider.GetKeyframeSequenceAsync,KeyframeSequenceProvider,`rbxassetid://{animationId}`)
			if success2 then keyframes.Parent = animationModel end -- Parent locked error was here
		end
		const animationName,animationGameName = animationInfo.Name,animation.Name
		local animationPath = '' do
			local nextParent = animation
			repeat
				task.wait()
				animationPath = `.{nextParent.Name}{animationPath}`
				nextParent = nextParent.Parent
			until nextParent == game or not nextParent
			animationPath = animationPath == `.{animationGameName}` and "animation isn't in-game instance" or animationPath:find('.') == 1 and animationPath:sub(2,-1) or animationPath
		end
		const infoFrame:Frame = createInstance('Frame',{Parent=logs,Name=animationUri,Size=UDim2.new(1,0,0,20),BackgroundColor3=COLORS.darkMidGrey,BorderSizePixel=0})
		infoFrame:SetAttribute('Selected',false)
		TweenService:Create(infoFrame,TweenInfo.new(.25,EASING_STYLE,Enum.EasingDirection.InOut,0,true),{BackgroundColor3=COLORS.green}):Play()
		if animationModel:FindFirstChildWhichIsA('KeyframeSequence') then animationModel.Parent = infoFrame else animationModel:Destroy() end
		const selectAnimation:TextButton = createInstance('TextButton',{Parent=infoFrame,Name='Select',AnchorPoint=Vector2.xAxis,Position=UDim2.fromScale(1,0),Size=UDim2.new(0,20,1,0),BackgroundTransparency=1,Text=''})
		const selectAnimationIcon:ImageLabel = createInstance('ImageLabel',{Parent=selectAnimation,AnchorPoint=Vector2.one/2,Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.8,.8),BackgroundTransparency=1,ImageContent=ANIMATION_IMAGES.white})
		const infoTitle:TextButton = createInstance('TextButton',{Parent=infoFrame,Name='Title',Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-30,1,0),BackgroundTransparency=1,Text=animationName,Font=FONT,TextColor3=COLORS.white,TextSize=14,ClipsDescendants=true})
		do -- select animation
			const function onActivated()
				const status = not infoFrame:GetAttribute('Selected')
				infoFrame:SetAttribute('Selected',status)
				selectAnimationIcon.ImageContent = ANIMATION_IMAGES[status and 'blue' or 'white']
			end
			selectAnimation.Activated:Connect(onActivated)
		end	
		do -- open misc
			const function onActivated()
				miscInfoName.Text = animationName
				miscInfoPath.Text = animationPath
				miscInfoId.Text = animationId
				logs.Visible = false
				misc.Visible = true
			end
			infoTitle.Activated:Connect(onActivated)
		end
	end
	do -- clear logs
		const function clearLogs(status)
			for _,v in logs:GetChildren() do
				if not v:IsA('Frame') or v:GetAttribute('Selected') ~= status then continue end
				v:Remove() -- How this fixes Parent locked error if old destroyed and new one 2 DIFFERENT frames?
				table.remove(loadedAnimations,table.find(loadedAnimations,v.Name))
			end
		end
		clrSelected.Activated:Connect(function()
			clearLogs(true)
		end)
		clrUnselected.Activated:Connect(function()
			clearLogs(false)
		end)
	end
	do -- save logs
		local debounce = false
		const function saveLogs(status)
			if debounce then return end
			debounce = true
			if not serializerStatus then
				notify('Serializer',inStudio and "Can't save in Studio" or 'Failed to save','blue')
				debounce = false
				return
			end
			for _,v in logs:GetChildren() do
				const animationSaves = v:FindFirstChildWhichIsA('Model')
				if not v:IsA('Frame') or (status ~= 'all' and v:GetAttribute('Selected') ~= status) or not animationSaves then continue end
				Serializer.Save(animationSaves,animationSaves.Name,{Mode='models',Binary=true,IgnoreDefaultProps=true})
			end
			notify('Serializer','Saved to executor')
			debounce = false
		end
		saveSelected.Activated:Connect(function()
			saveLogs(true)
		end)
		saveAll.Activated:Connect(function()
			saveLogs('all')
		end)
	end	
	const function getAnimationInstance(instance:Instance):Animator?|Humanoid?
		if not instance then return end
		task.wait(.5) -- can't get humanoid or animator without delay on respawn
		local animator,humanoid
		for _,v in instance:GetDescendants() do
			if v:IsA('Animator') then animator = v elseif v:IsA('Humanoid') then humanoid = v end
		end
		return animator or humanoid
	end
	const function loadPlayingAnimationTracks(instance:Animator?|Humanoid?)
		if not instance then return end
		for _,v in instance:GetPlayingAnimationTracks() do
			addAnimationInfo(v)
		end
	end
	const function animateLoadbar()
		const loadBar:Frame = createInstance('Frame',{Parent=mainTitleFrame,Name='Loadbar',Size=UDim2.fromScale(0,1),BackgroundColor3=COLORS.green,BorderSizePixel=0,ZIndex=2})
		Debris:AddItem(loadBar,1)
		TweenService:Create(loadBar,TweenInfo.new(.5,EASING_STYLE,EASING_DIRECTION),{Size=UDim2.fromScale(1,1)}):Play()
		task.wait(.5)
		TweenService:Create(loadBar,TweenInfo.new(.5,Enum.EasingStyle.Linear),{BackgroundTransparency=1}):Play()
	end
	do -- scan yourself
		local enabled = false
		const connections = {}
		const function onActivated()
			enabled = not enabled
			scanYourself.BackgroundTransparency = enabled and .5 or 0
			task.spawn(animateLoadbar)
			if enabled then
				const function scan()
					const animationInstance = getAnimationInstance(owner.Character)
					if not animationInstance or not enabled then return end
					connections.load = killConnection(connections.load)
					connections.load = animationInstance.AnimationPlayed:Connect(addAnimationInfo)
					loadPlayingAnimationTracks(animationInstance)
				end
				connections.respawn = owner.CharacterAdded:Connect(scan)
				scan()
			else
				for _,v in connections do
					killConnection(v)
				end
				table.clear(connections)
			end
		end
		scanYourself.Activated:Connect(onActivated)
	end
	do -- scan other players
		local enabled = false
		const connections = {}
		const function onActivated()
			enabled = not enabled
			scanPlayers.BackgroundTransparency = enabled and .5 or 0
			task.spawn(animateLoadbar)
			if enabled then
				const function detect(player:Player)
					const user = player.User:ToString()
					const loadConnectionName = `load_{user}`
					const function scan()
						const animationInstance = getAnimationInstance(player.Character)
						if not animationInstance or not enabled then return end
						connections[loadConnectionName] = killConnection(connections[loadConnectionName])
						connections[loadConnectionName] = animationInstance.AnimationPlayed:Connect(addAnimationInfo)
						loadPlayingAnimationTracks(animationInstance)
					end
					connections[`respawn_{user}`] = player.CharacterAdded:Connect(scan)
					scan()
				end
				connections.join = Players.PlayerAdded:Connect(detect)
				for _,v in Players:GetPlayers() do
					if v ~= owner then task.spawn(detect,v) end
				end
			else
				for _,v in connections do
					killConnection(v)
				end
				table.clear(connections)
			end
		end
		scanPlayers.Activated:Connect(onActivated)
	end
	do -- scan highlighted
		local selected,lastSelected,lastHoverHighlight:Highlight?
		local enabled = false
		const connections,highlighted = {},{}
		--[[const inputContext:InputContext = createInstance('InputContext',{Parent=AL})
		const highlight:InputAction = createInstance('InputAction',{Parent=inputContext,Name='Highlight'})
		createInstance('InputBinding',{Parent=highlight,Name='PC',KeyCode='MouseLeftButton'})
		createInstance('InputBinding',{Parent=highlight,Name='Mobile',KeyCode='None'})]] -- still no touch release keycode
		const function removeLastHoverHighlight()
			if not lastHoverHighlight or not lastHoverHighlight.Parent then return end
			lastHoverHighlight:Destroy()
			lastHoverHighlight = nil
		end
		const function onActivated()
			enabled = not enabled
			scanLighlighted.BackgroundTransparency = enabled and .5 or 0
			task.spawn(animateLoadbar)
			if enabled then
				notify('Highlight','Select a rig and click to confirm','highlight')
				const function onBindToSimulation()
					local ray do
						const raycastParams = RaycastParams.new()
						raycastParams.FilterType = Enum.RaycastFilterType.Exclude
						raycastParams:AddToFilter(owner.Character)
						const mouseOrigin = mouse.Origin
						ray = workspace:Raycast(mouseOrigin.Position,vector.normalize(mouseOrigin.LookVector)*10000,raycastParams)
					end
					if ray then
						local lastParent = ray.Instance
						repeat
							task.wait()
							const animationInstance = lastParent:FindFirstChildWhichIsA('Humanoid') or lastParent:FindFirstChildWhichIsA('Animator')
							selected = animationInstance and animationInstance.Parent
							lastParent = lastParent.Parent
						until animationInstance or lastParent == game
					end
					if selected and selected ~= lastSelected and not highlighted[selected] then
						lastSelected = selected
						removeLastHoverHighlight()
						const hoverHighlight:Highlight = createInstance('Highlight',{Parent=selected,Name='HoverHighlight',FillTransparency=1})
						lastHoverHighlight = hoverHighlight
					elseif not selected then
						lastSelected = nil
						removeLastHoverHighlight()
					end
				end
				connections.hover = RunService:BindToSimulation(onBindToSimulation)
				const function onButton1Up()
					const clickSelected = selected
					if not clickSelected or highlighted[clickSelected] then return end
					const selectHighlight:Highlight = createInstance('Highlight',{Parent=clickSelected,Name='SelectHighlight',FillColor=COLORS.blue})
					highlighted[clickSelected] = selectHighlight
					TweenService:Create(selectHighlight,TweenInfo.new(.5,EASING_STYLE,Enum.EasingDirection.InOut,-1,true),{FillTransparency=.75,OutlineTransparency=.5}):Play()
					const animationInstance = getAnimationInstance(clickSelected)
					if not animationInstance or not enabled then return end
					connections[clickSelected] = animationInstance.AnimationPlayed:Connect(addAnimationInfo)
					loadPlayingAnimationTracks(animationInstance)
				end
				connections.select = mouse.Button1Up:Connect(onButton1Up) -- mb change this to IAS sometime
			else
				for _,v in connections do
					killConnection(v)
				end
				table.clear(connections)
				removeLastHoverHighlight()
				for _,v:Highlight? in highlighted do
					if v.Parent then v:Destroy() end
				end
				table.clear(highlighted)
			end
		end
		scanLighlighted.Activated:Connect(onActivated)
	end
	do -- auto scan
		local thread
		local enabled = false
		const connections = {}
		const function onActivated()
			enabled = not enabled
			autoScan.BackgroundTransparency = enabled and .5 or 0
			notify('Auto Scan',`Auto scan {enabled and 'ENABLED' or 'DISABLED'}`,'white')
			if enabled then
				const function scan(instance)
					const animationInstance = getAnimationInstance(instance)
					if not animationInstance or not enabled then return end
					connections[instance] = animationInstance.AnimationPlayed:Connect(addAnimationInfo)
					loadPlayingAnimationTracks(animationInstance)
				end
				connections.updating = workspace.DescendantAdded:Connect(scan)
				thread = task.spawn(function()
					for _,v in workspace:GetDescendants() do
						task.spawn(scan,v)
					end
				end)
			else
				for _,v in connections do
					killConnection(v)
				end
				table.clear(connections)
				thread = killThread(thread)
			end
		end
		autoScan.Activated:Connect(onActivated)
	end
end
