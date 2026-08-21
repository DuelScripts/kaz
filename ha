repeat task.wait() until game:IsLoaded()
local Players, RunService, UIS, TS, Lighting, HS = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("TweenService"), game:GetService("Lighting"), game:GetService("HttpService")
local LP = Players.LocalPlayer
local Workspace = game:GetService("Workspace")

-- ============================================================
-- MachoHUB v1.6 (Black & White + RGB Glow) - TP BAT (V4MP Style) + RESET + AUTO TP + ROSE MODE
-- ============================================================
local _isfile=isfile or function()return false end
local _readfile=readfile or function()return nil end
local _writefile=writefile or function()end
local getconnections=getconnections or get_signal_cons or getconnects or function()return{}end

-- ============================================================
-- TP BAT (V4MP Style) LEAKED BY OVERSEER https://discord.gg/n5dhp2Ewx
-- ============================================================
local tpBatEnabled = false
local tpBatConn = nil
local setTpBatVisual = nil

local _VezyBatSlapList = {"Bat","Slap","Iron Slap","Gold Slap","Diamond Slap","Emerald Slap","Ruby Slap","Dark Matter Slap","Flame Slap","Nuclear Slap","Galaxy Slap","Glitched Slap"}
local _VezyHittingCooldown = false

local function _VezyGetBat()
    local c=LP.Character
    if not c then return nil end
    local bp=LP:FindFirstChildOfClass("Backpack")
    for _,name in ipairs(_VezyBatSlapList) do
        local t=c:FindFirstChild(name) or (bp and bp:FindFirstChild(name))
        if t then return t end
    end
    for _,ch in ipairs(c:GetChildren()) do
        if ch:IsA("Tool") and ch.Name:lower():find("bat") then return ch end
    end
    if bp then
        for _,ch in ipairs(bp:GetChildren()) do
            if ch:IsA("Tool") and ch.Name:lower():find("bat") then return ch end
        end
    end
    return nil
end

local function _VezyGetClosestPlayer()
    local root=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local closest,minDist=nil,math.huge
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=LP and plr.Character then
            local tRoot=plr.Character:FindFirstChild("HumanoidRootPart")
            local hum=plr.Character:FindFirstChildOfClass("Humanoid")
            if tRoot and hum and hum.Health>0 then
                local dist=(tRoot.Position-root.Position).Magnitude
                if dist<minDist then minDist=dist;closest=tRoot end
            end
        end
    end
    return closest
end

local function _VezyTryHitBat()
    if _VezyHittingCooldown then return end
    local char=LP.Character
    if not char then return end
    local bat=_VezyGetBat()
    if not bat then return end
    local hum=char:FindFirstChildOfClass("Humanoid")
    if bat.Parent~=char and hum then
        pcall(function() hum:EquipTool(bat) end)
        task.wait(0.05)
    end
    local remote=bat:FindFirstChildOfClass("RemoteEvent")
    if remote and remote:IsA("RemoteEvent") then
        pcall(function() remote:FireServer() end)
    else
        pcall(function() bat:Activate() end)
    end
end

local function startTpBat()
    if tpBatConn then task.cancel(tpBatConn);tpBatConn=nil end
    tpBatConn=task.spawn(function()
        while tpBatEnabled do
            task.wait(0.05)
            pcall(function()
                local target=_VezyGetClosestPlayer()
                if not target then return end
                local char=LP.Character
                if not char then return end
                local hrp=char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local dist=(target.Position-hrp.Position).Magnitude
                if dist>8 then
                    hrp.CFrame=CFrame.new(target.Position+Vector3.new(0,2,0))*CFrame.Angles(0,math.random()*math.pi*2,0)
                    hrp.AssemblyLinearVelocity=Vector3.zero
                end
                _VezyTryHitBat()
            end)
        end
    end)
end

local function stopTpBat()
    tpBatEnabled=false
    if tpBatConn then task.cancel(tpBatConn);tpBatConn=nil end
end

-- ============================================================
-- INSTA RESET (CURSED RESET)
-- ============================================================
local cursedInstaReset
do
local cursedResetRemote = nil
local CURSED_RESET_GUID = "f888ee6e-c86d-46e1-93d7-0639d6635d42"

local function findCursedResetRemote()
    if cursedResetRemote then return cursedResetRemote end
    for _,desc in ipairs(game:GetDescendants()) do
        if desc:IsA("RemoteEvent") and desc.Name:sub(1,3)=="RE/" then
            cursedResetRemote=desc
            return cursedResetRemote
        end
    end
    return nil
end

cursedInstaReset = function()
    local remote = findCursedResetRemote()
    if not remote then return end

    local character=LP.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")

    if humanoid and humanoid.Health<=0 then
        pcall(function() remote:FireServer(CURSED_RESET_GUID,LP,"balloon") end)
        return
    end

    local resetDetected=false
    local conns={}

    if humanoid then
        table.insert(conns, humanoid.Died:Connect(function() resetDetected=true end))
        table.insert(conns, humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            if humanoid.Health<=0 then resetDetected=true end
        end))
    end
    if character then
        table.insert(conns, character.AncestryChanged:Connect(function(_,parent)
            if not parent then resetDetected=true end
        end))
    end

    task.spawn(function()
        for _=1,50 do
            if resetDetected then break end
            pcall(function() remote:FireServer(CURSED_RESET_GUID,LP,"balloon") end)
            task.wait()
        end
        for _,conn in ipairs(conns) do
            pcall(function() conn:Disconnect() end)
        end
    end)
end

task.spawn(function()
    task.wait(2)
    if cursedResetRemote then return end
    findCursedResetRemote()
end)

pcall(function()
    if hookfunction and newcclosure then
        local oldFire
        oldFire=hookfunction(Instance.new("RemoteEvent").FireServer,newcclosure(function(self,...)
            if not cursedResetRemote and typeof(self)=="Instance" and self:IsA("RemoteEvent") and self.Name:sub(1,3)=="RE/" then
                cursedResetRemote=self
            end
            return oldFire(self,...)
        end))
    end
end)
end

-- ============================================================
-- STATE
-- ============================================================
local State={
    normalSpeed=59,carrySpeed=29,laggerSpeed=10.1,laggerCarrySpeed=29,
    laggerCarryEnabled=false,speedToggled=false,laggerEnabled=false,
    infJumpEnabled=false,antiRagdollEnabled=false,fpsBoostEnabled=false,
    guiVisible=true,uiLocked=false,isStealing=false,stealStartTime=nil,
    lastStealTick=0,autoLeftEnabled=false,autoRightEnabled=false,
    medusaLastUsed=0,medusaDebounce=false,medusaCounterEnabled=false,
    medusaResetEnabled=false,batAimbotToggled=false,autoSwingEnabled=false,
    hittingCooldown=false,batCounterEnabled=false,batCounterDebounce=false,
    batV2Toggled=false,batV2HittingCooldown=false,dropEnabled=false,
    _tpInProgress=false,lastMoveDir=Vector3.new(0,0,0),unwalkEnabled=false,
    _prevCarry=29,_prevSpeed=false,antiBatEnabled=false,
    autoTpJumpDebounce=false,autoTpJumpCount=0,stretchRezEnabled=false,
    roseModeEnabled=false,aimbotSpeed=59,batV2Speed=59,autoPlaySpeed=59,
    buttonsLocked=false,buttonPositions={},tpBatEnabled=false,
    autoTpEnabled=false,autoTpHeight=20,hideButtons=false
}

local Keys={
    speed=Enum.KeyCode.Q,guiHide=Enum.KeyCode.LeftControl,
    autoLeft=Enum.KeyCode.L,autoRight=Enum.KeyCode.R,
    lagger=Enum.KeyCode.Unknown,tpDown=Enum.KeyCode.Unknown,
    drop=Enum.KeyCode.H,aimbot=Enum.KeyCode.Unknown,
    batV2=Enum.KeyCode.Unknown,tpBat=Enum.KeyCode.Unknown,
    reset=Enum.KeyCode.T,autoTP=Enum.KeyCode.Unknown
}

local Steal={AutoStealEnabled=false,StealRadius=20,StealDuration=0.25,Data={},plotCache={},plotCacheTime={},cachedPrompts={},promptCacheTime=0}
local CONFIG_FILE="MachoHubConfig.json"
local MOVE_KEYS={[Enum.KeyCode.W]=true,[Enum.KeyCode.A]=true,[Enum.KeyCode.S]=true,[Enum.KeyCode.D]=true,[Enum.KeyCode.Up]=true,[Enum.KeyCode.Left]=true,[Enum.KeyCode.Down]=true,[Enum.KeyCode.Right]=true}
local PLOT_CACHE_DURATION=2
local PROMPT_CACHE_REFRESH=0.15
local STEAL_COOLDOWN=0.1
local MEDUSA_COOLDOWN=25
local DROP_AUTO_OFF_DELAY=0.15
local Conns={autoSteal=nil,antiRag=nil,aimbot=nil,batV2Aimbot=nil,anchor={},batCounter=nil,unwalk=nil,tpBat=nil}
local h,hrp
local miniToggleBtn
local setInfJump,setAntiRag,setFps,setMedusaCounter,setMedusaReset
local setUnwalkToggle,setAutoSwing,setInstaGrab,setBatCounter
local setStretchRez,setRoseMode,setLockBtns,setAutoTp,setHideButtons
local setupMedusaCounter,stopMedusaCounter
local startAntiRagdoll,stopAntiRagdoll
local applyFPSBoost
local startAutoSteal,stopAutoSteal
local startAutoLeft,stopAutoLeft,startAutoRight,stopAutoRight
local startBatAimbot,stopBatAimbot,startBatCounter,stopBatCounter
local startBatV2Aimbot,stopBatV2Aimbot
local runDropBrainrot,stopDropBrainrot
local startUnwalk,stopUnwalk
local saveConfig,loadConfig
local doTpDownRaycast
local keybindBtnRefs={}
local normalBox,carryBox,laggerBox,laggerCarryBox
local aimbotSpeedBox,batV2SpeedBox,autoPlaySpeedBox
local radBox2,durBox2
local candyBtnRefs={}
local animStatusLbl
local candyContainer
local uiScaleObj
local lockBtn
local progressFill,progressPct,progressRadLbl,pbFrame,stealLbl,fillRegion
local autoTpJumpConn
local autoTpHeightBox
local toggleStateSetters = {}
local _mvDrag,_mvInput,_mvStart,_mvStartPos=false,nil,nil,nil
local _mvMoved=false

-- ============================================================
-- TP DOWN ORIGINAL (TRELPZZ.XS)
-- ============================================================
local _lastTPDownTime=0

local function doTpDownRaycast(force)
    pcall(function()
        local c=LP.Character
        if not c then return end
        local root=c:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local hum=c:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health<=0 then return end
        local now=tick()
        if now-_lastTPDownTime<0.08 then return end
        _lastTPDownTime=now
        local rp=RaycastParams.new()
        rp.FilterDescendantsInstances={c}
        rp.FilterType=Enum.RaycastFilterType.Exclude
        local res=Workspace:Raycast(root.Position,Vector3.new(0,-500,0),rp)
        local targetY
        if res then
            targetY=res.Position.Y+(hum.HipHeight or 2)+(root.Size.Y/2)+0.1
        else
            targetY=-7.00
        end
        local _,yaw,_=root.CFrame:ToEulerAnglesYXZ()
        root.CFrame=CFrame.new(root.Position.X,targetY,root.Position.Z)*CFrame.Angles(0,yaw,0)
        root.Velocity=Vector3.zero
    end)
end

-- ============================================================
-- AUTO TP ORIGINAL (TRELPZZ.XS)
-- ============================================================
local function startAutoTp()
    if autoTpJumpConn then autoTpJumpConn:Disconnect() end
    State.autoTpJumpCount=0
    autoTpJumpConn=UIS.JumpRequest:Connect(function()
        if not State.autoTpEnabled then return end
        State.autoTpJumpCount=State.autoTpJumpCount+1
        if State.autoTpJumpCount>=4 then
            State.autoTpJumpCount=0
            if State.autoTpJumpDebounce then return end
            State.autoTpJumpDebounce=true
            doTpDownRaycast(true)
            task.wait(0.2)
            State.autoTpJumpDebounce=false
        end
    end)
end

local function stopAutoTp()
    if autoTpJumpConn then autoTpJumpConn:Disconnect();autoTpJumpConn=nil end
    State.autoTpJumpDebounce=false
    State.autoTpJumpCount=0
end

-- ============================================================
-- GAMEPAD HELPERS
-- ============================================================
local GAMEPAD_KEYS={
    [Enum.KeyCode.ButtonA]=true,[Enum.KeyCode.ButtonB]=true,
    [Enum.KeyCode.ButtonX]=true,[Enum.KeyCode.ButtonY]=true,
    [Enum.KeyCode.ButtonL1]=true,[Enum.KeyCode.ButtonR1]=true,
    [Enum.KeyCode.ButtonL2]=true,[Enum.KeyCode.ButtonR2]=true,
    [Enum.KeyCode.ButtonL3]=true,[Enum.KeyCode.ButtonR3]=true,
    [Enum.KeyCode.ButtonStart]=true,[Enum.KeyCode.ButtonSelect]=true,
    [Enum.KeyCode.DPadUp]=true,[Enum.KeyCode.DPadDown]=true,
    [Enum.KeyCode.DPadLeft]=true,[Enum.KeyCode.DPadRight]=true,
}

local function isGamepadInput(inp)
    return inp and inp.UserInputType and inp.UserInputType.Name:match("^Gamepad")~=nil
end

local function isBindableInput(inp)
    if not inp or inp.KeyCode==Enum.KeyCode.Unknown then return false end
    if inp.UserInputType==Enum.UserInputType.Keyboard then return true end
    return isGamepadInput(inp) and GAMEPAD_KEYS[inp.KeyCode]==true
end

local function getKeyLabel(key,isGamepad)
    if isGamepad then return "🎮"..key.Name:sub(1,6) end
    return key.Name:sub(1,7)
end

-- ============================================================
-- ANIMATION PACKS
-- ============================================================
local PACKS={
    ["Adidas Sports"]={WalkAnim=18537392113,RunAnim=18537384940,JumpAnim=18537380791,FallAnim=18537367238,SwimIdle=18537387180,Swim=18537389531,Animation1=18537376492,Animation2=18537371272,ClimbAnim=18537363391},
    ["Adidas Community"]={WalkAnim=122150855457006,RunAnim=82598234841035,JumpAnim=75290611992385,FallAnim=98600215928904,SwimIdle=109346520324160,Swim=133308483266208,Animation1=122257458498464,Animation2=102357151005774,ClimbAnim=88763136693023},
    ["Adidas Aura"]={WalkAnim=83842218823011,RunAnim=118320322718866,JumpAnim=109996626521204,FallAnim=95603166884636,SwimIdle=94922130551805,Swim=134530128383903,Animation1=110211186840347,Animation2=114191137265065,ClimbAnim=97824616490448},
    ["Wicked Popular"]={WalkAnim=92072849924640,RunAnim=72301599441680,JumpAnim=104325245285198,FallAnim=121152442762481,Animation1=118832222982049,ClimbAnim=131326830509784,SwimIdle=113199415118199,Swim=99384245425157,Animation2=76049494037641},
    ["Elder"]={WalkAnim=10921111375,RunAnim=10921104374,JumpAnim=10921107367,FallAnim=10921105765,SwimIdle=10921110137,Swim=10921108971,ClimbAnim=10921100400,Animation1=10921101664,Animation2=10921102574},
    ["Zombie"]={WalkAnim=10921355261,RunAnim=616163682,JumpAnim=10921351278,FallAnim=10921350320,SwimIdle=10921353442,Swim=10921352344,Animation1=10921344533,Animation2=10921345376,ClimbAnim=10921343576},
    ["Mage"]={WalkAnim=10921152678,RunAnim=10921148209,JumpAnim=10921149743,FallAnim=10921148939,SwimIdle=10921151661,Swim=10921150788,ClimbAnim=10921143404,Animation1=10921144709,Animation2=10921145797},
    ["Catwalk Glam"]={WalkAnim=109168724482748,RunAnim=81024476153754,JumpAnim=116936326516985,FallAnim=92294537340807,SwimIdle=98854111361360,Swim=134591743181628,ClimbAnim=119377220967554,Animation1=133806214992291,Animation2=94970088341563},
    ["Astronaut"]={WalkAnim=10921046031,RunAnim=10921039308,JumpAnim=10921042494,FallAnim=10921040576,SwimIdle=10921045006,Swim=10921044000,ClimbAnim=10921032124,Animation1=10921034824,Animation2=10921036806},
    ["Werewolf"]={WalkAnim=10921342074,RunAnim=10921336997,FallAnim=10921337907,SwimIdle=10921341319,Swim=10921340419,ClimbAnim=10921329322,Animation1=10921330408,Animation2=10921333667},
    ["Superhero"]={WalkAnim=10921298616,RunAnim=10921291831,JumpAnim=10921294559,FallAnim=10921293373,SwimIdle=10921297391,Swim=10921295495,ClimbAnim=10921286911,Animation1=10921288909,Animation2=10921290167},
    ["Toy"]={WalkAnim=10921312010,RunAnim=10921306285,JumpAnim=10921308158,FallAnim=10921307241,SwimIdle=10921310341,Swim=10921309319,ClimbAnim=10921300839,Animation1=10921301576},
    ["No Boundaries"]={WalkAnim=18747074203,RunAnim=18747070484,JumpAnim=18747069148,FallAnim=18747062535,SwimIdle=18747071682,Swim=18747073181,ClimbAnim=18747060903,Animation1=18747067405,Animation2=18747063918},
    ["NFL"]={WalkAnim=110358958299415,RunAnim=117333533048078,JumpAnim=119846112151352,FallAnim=129773241321032,SwimIdle=79090109939093,Swim=132697394189921,ClimbAnim=134630013742019,Animation1=92080889861410,Animation2=74451233229259},
    ["Vampire"]={WalkAnim=10921326949,RunAnim=10921320299,JumpAnim=10921322186,FallAnim=10921321317,SwimIdle=10921325443,Swim=10921324408,ClimbAnim=10921314188,Animation1=10921315373},
    ["Ninja"]={Run=656118852,Walk=656121766,Jump=656117878,Fall=656115606,Swim=656119721,SwimIdle=656121397,Climb=656114359,Idle={656117400,656118341}},
    ["Robot"]={Run=616091570,Walk=616095330,Jump=616090535,Fall=616087089,Swim=616092998,SwimIdle=616094091,Climb=616086039,Idle={616088211,616089559}},
    ["Levitation"]={Run=616010382,Walk=616013216,Jump=616008936,Fall=616005863,Swim=616011509,SwimIdle=616012453,Climb=616003713,Idle={616006778,616008087}},
    ["Stylish"]={Run=616140816,Walk=616146177,Jump=616139451,Fall=616134815,Swim=616143378,SwimIdle=616144772,Climb=616133594,Idle={616136790,616138447}},
    ["Bubbly"]={Run=910025107,Walk=910034870,Jump=910016857,Fall=910001910,Swim=910028158,SwimIdle=910030921,Climb=909997997,Idle={910004836,910009958}},
    ["Cartoon"]={Run=742638842,Walk=742640026,Jump=742637942,Fall=742637151,Swim=742639220,SwimIdle=742639812,Climb=742636889,Idle={742637544,742638445}},
    ["Amazon Unboxed"]={WalkAnim=90478085024465,RunAnim=134824450619865,JumpAnim=121454505477205,FallAnim=94788218468396,SwimIdle=129126268464847,Swim=105962919001086,ClimbAnim=121145883950231,Animation1=98281136301627},
    ["Wicked Dancing"]={WalkAnim=73718308412641,RunAnim=135515454877967,JumpAnim=78508480717326,FallAnim=78147885297412,SwimIdle=129183123083281,Swim=110657013921774,ClimbAnim=129447497744818,Animation1=92849173543269,Animation2=132238900951109},
    ["Normal"]={Walk=507777826,Run=507767714,Jump=507765000,Fall=507767968,Climb=507765644,Swim=507784897,Idle={507766388,507766666}},
}

local currentPackName, applyPack
do
local applying=false
currentPackName="None"

local function waitForAnimate(char)
    for _=1,40 do
        local a=char:FindFirstChild("Animate")
        if a and a:FindFirstChild("idle") and a:FindFirstChild("run") and a:FindFirstChild("walk") then return a end
        task.wait(0.1)
    end
    return nil
end

local function setAnim(obj,id)
    if obj and id then obj.AnimationId="rbxassetid://"..tostring(id) end
end

local function stopAllTracks(hum)
    if not hum then return end
    for _,t in ipairs(hum:GetPlayingAnimationTracks())do pcall(function()t:Stop(0)end)end
end

local function ensureAnim(folder,name)
    if not folder then return nil end
    local a=folder:FindFirstChild(name)
    if not a then a=Instance.new("Animation");a.Name=name;a.Parent=folder end
    return a
end

local function pick(pack,...)
    for i=1,select("#",...)do
        local k=select(i,...)
        local v=pack[k]
        if v~=nil then return v end
    end
    return nil
end

applyPack = function(packName)
    if applying then return false end
    applying=true
    local pack=PACKS[packName]
    if not pack then applying=false return false end
    local char=LP.Character or LP.CharacterAdded:Wait()
    local animate=waitForAnimate(char)
    if not animate then applying=false return false end
    local hum=char:FindFirstChildOfClass("Humanoid")
    stopAllTracks(hum)
    local function set(folder,name,id)
        local obj=ensureAnim(animate:FindFirstChild(folder),name)
        setAnim(obj,id)
    end
    set("walk","WalkAnim",pick(pack,"WalkAnim","Walk"))
    set("run","RunAnim",pick(pack,"RunAnim","Run"))
    set("jump","JumpAnim",pick(pack,"JumpAnim","Jump"))
    set("fall","FallAnim",pick(pack,"FallAnim","Fall"))
    set("climb","ClimbAnim",pick(pack,"ClimbAnim","Climb"))
    set("swim","Swim",pick(pack,"Swim"))
    set("swimidle","SwimIdle",pick(pack,"SwimIdle")or pick(pack,"Swim"))
    local idleFolder=animate:FindFirstChild("idle")
    if idleFolder then
        local a1=pick(pack,"Animation1")
        local a2=pick(pack,"Animation2")
        if a1 or a2 then
            setAnim(ensureAnim(idleFolder,"Animation1"),a1 or a2)
            setAnim(ensureAnim(idleFolder,"Animation2"),a2 or a1)
        elseif pack.Idle and #pack.Idle>0 then
            setAnim(ensureAnim(idleFolder,"Animation1"),pack.Idle[1])
            setAnim(ensureAnim(idleFolder,"Animation2"),pack.Idle[2]or pack.Idle[1])
        end
    end
    animate.Disabled=true
    task.wait(0.06)
    animate.Disabled=false
    if hum then pcall(function()hum:ChangeState(Enum.HumanoidStateType.Landed);task.wait(0.03);hum:ChangeState(Enum.HumanoidStateType.Running)end)end
    currentPackName=packName
    applying=false
    return true
end
end

-- ============================================================
-- ANTI-RAGDOLL
-- ============================================================
startAntiRagdoll=function()
    if Conns.antiRag then return end
    Conns.antiRag=RunService.Heartbeat:Connect(function()
        if not State.antiRagdollEnabled then return end
        local char=LP.Character
        if not char then return end
        local hum=char:FindFirstChildOfClass("Humanoid")
        local root=char:FindFirstChild("HumanoidRootPart")
        if not(hum and root)then return end
        local s=hum:GetState()
        local ragdolled=(s==Enum.HumanoidStateType.Physics or s==Enum.HumanoidStateType.Ragdoll or s==Enum.HumanoidStateType.FallingDown)
        local endTime=LP:GetAttribute("RagdollEndTime")
        if endTime and(endTime-Workspace:GetServerTimeNow())>0 then ragdolled=true end
        if ragdolled then
            pcall(function()LP:SetAttribute("RagdollEndTime",Workspace:GetServerTimeNow())end)
            for _,d in ipairs(char:GetDescendants())do
                if d:IsA("BallSocketConstraint")or(d:IsA("Attachment")and d.Name:find("RagdollAttachment"))then d:Destroy()end
            end
            for _,obj in ipairs(char:GetDescendants())do
                if obj:IsA("Motor6D")and obj.Enabled==false then obj.Enabled=true end
            end
            if hum.Health>0 then hum:ChangeState(Enum.HumanoidStateType.Running)end
            Workspace.CurrentCamera.CameraSubject=hum
            root.Anchored=false
            root.AssemblyLinearVelocity=Vector3.zero
            root.AssemblyAngularVelocity=Vector3.zero
        end
    end)
end

stopAntiRagdoll=function()
    if Conns.antiRag then Conns.antiRag:Disconnect();Conns.antiRag=nil end
end

-- ============================================================
-- FPS BOOST
-- ============================================================
applyFPSBoost=function() pcall(function() setfpscap(999999999) end); local function pO(v) pcall(function() if v:IsA("MeshPart") then v.CastShadow=false; v.RenderFidelity=Enum.RenderFidelity.Performance elseif v:IsA("BasePart") then v.CastShadow=false; v.Material=Enum.Material.Plastic; v.Reflectance=0 elseif v:IsA("Decal") or v:IsA("Texture") then v.Transparency=1 elseif v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") or v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then v.Enabled=false end end) end; for _,v in pairs(workspace:GetDescendants()) do pO(v) end; pcall(function() local L=game:GetService("Lighting"); for _,v in pairs(L:GetDescendants()) do pcall(function() if v:IsA("BloomEffect") or v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") then v.Enabled=false end end) end; L.GlobalShadows=false; L.FogEnd=9e9; L.Brightness=0 end); workspace.DescendantAdded:Connect(function(v) if State.fpsBoostEnabled then task.spawn(pO,v) end end) end

-- ============================================================
-- CLEAN OLD GUIs
-- ============================================================
for _,name in pairs({"VyseSlottedGUI","VyseAsireGUI","VyseAsireHubV4","VyseAsireHubV5","OpiumGGV5_2","LeartHubV2","Trelpzz","MachoHUB"})do
    pcall(function()local o=game:GetService("CoreGui"):FindFirstChild(name);if o then o:Destroy()end end)
    pcall(function()local o=LP:WaitForChild("PlayerGui"):FindFirstChild(name);if o then o:Destroy()end end)
end

-- ============================================================
-- GUI
-- ============================================================
local gui=Instance.new("ScreenGui")
gui.Name="ZHENHUB"
gui.ResetOnSpawn=false
gui.DisplayOrder=10
gui.IgnoreGuiInset=true
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
if not pcall(function() gui.Parent=game:GetService("CoreGui") end) then gui.Parent=LP:WaitForChild("PlayerGui") end

-- ===== MACHOHUB BLACK & WHITE THEME =====
local PINK = Color3.fromRGB(152,154,164)       -- mid accent (neutral)
local PINK_DARK = Color3.fromRGB(30,30,36)     -- near-black (buttons/pills/dark text)
local PINK_LIGHT = Color3.fromRGB(236,236,242) -- near-white (rows/content/light text)
local PINK_BG = Color3.fromRGB(13,13,16)       -- black background
local WHITE = Color3.fromRGB(255,255,255)
local CORNER = 30
local GUI_W, GUI_H = 420, 470
local SIDEBAR_W = 195

local mainOuter=Instance.new("Frame",gui)
mainOuter.Size=UDim2.new(0,GUI_W,0,GUI_H)
mainOuter.Position=UDim2.new(0,20,0,2)
mainOuter.BackgroundColor3 = PINK_BG
mainOuter.BackgroundTransparency = 0
mainOuter.BorderSizePixel = 0
mainOuter.ClipsDescendants = true
Instance.new("UICorner",mainOuter).CornerRadius=UDim.new(0,CORNER)

-- Scale for open/close animation
local menuScale = Instance.new("UIScale", mainOuter)
menuScale.Scale = 1
local showGui, hideGui

-- DRAG THE MENU
local _dragging,_dragStart,_startPos=false,nil,nil
mainOuter.InputBegan:Connect(function(inp)
    if State.uiLocked then return end
    if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
        _dragging=true;_dragStart=inp.Position;_startPos=mainOuter.Position
        inp.Changed:Connect(function()
            if inp.UserInputState==Enum.UserInputState.End then _dragging=false end
        end)
    end
end)
UIS.InputChanged:Connect(function(inp)
    if not _dragging or State.uiLocked then return end
    if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
        local dx=inp.Position.X-_dragStart.X
        local dy=inp.Position.Y-_dragStart.Y
        mainOuter.Position=UDim2.new(_startPos.X.Scale,_startPos.X.Offset+dx,_startPos.Y.Scale,_startPos.Y.Offset+dy)
    end
end)

-- Sidebar
local tabContainer
do
local sidebar = Instance.new("Frame", mainOuter)
sidebar.Size = UDim2.new(0, SIDEBAR_W, 1, 0)
sidebar.Position = UDim2.new(0, 0, 0, 0)
sidebar.BackgroundTransparency = 1
sidebar.BorderSizePixel = 0
sidebar.ClipsDescendants = true
local sidebarCorner = Instance.new("UICorner", sidebar)
sidebarCorner.CornerRadius = UDim.new(0, CORNER)

local sidebarCanvas = Instance.new("CanvasGroup", sidebar)
sidebarCanvas.Size = UDim2.new(1, 60, 1, 0)
sidebarCanvas.Position = UDim2.new(0, 0, 0, 0)
sidebarCanvas.BackgroundColor3 = PINK_BG
sidebarCanvas.BackgroundTransparency = 0
sidebarCanvas.BorderSizePixel = 0
sidebarCanvas.ClipsDescendants = true
local canvasCorner = Instance.new("UICorner", sidebarCanvas)
canvasCorner.CornerRadius = UDim.new(0, CORNER)

-- BACKGROUND WATERMARK "MachoHUB" (no image asset, solid black)
local sidebarWM = Instance.new("TextLabel", sidebarCanvas)
sidebarWM.Size = UDim2.new(0, SIDEBAR_W - 16, 1, 0)
sidebarWM.Position = UDim2.new(0, 8, 0, 0)
sidebarWM.BackgroundTransparency = 1
sidebarWM.Text = "ZHENHUB"
sidebarWM.TextColor3 = WHITE
sidebarWM.TextTransparency = 0.9
sidebarWM.Font = Enum.Font.GothamBlack
sidebarWM.TextSize = 44
sidebarWM.TextWrapped = true
sidebarWM.TextXAlignment = Enum.TextXAlignment.Center
sidebarWM.TextYAlignment = Enum.TextYAlignment.Center

-- Tab container
tabContainer = Instance.new("Frame", sidebar)
tabContainer.Size = UDim2.new(0, 122, 0, 400)
tabContainer.AnchorPoint = Vector2.new(0.5, 0.5)
tabContainer.Position = UDim2.new(0.50, 0, 0.44, 0)
tabContainer.BackgroundTransparency = 1

local tabLayout = Instance.new("UIListLayout", tabContainer)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Padding = UDim.new(0, 12)
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Top

-- Branding
local brandFrame = Instance.new("Frame", sidebar)
brandFrame.Size = UDim2.new(1, -24, 0, 54)
brandFrame.Position = UDim2.new(0, 12, 1, -58)
brandFrame.BackgroundTransparency = 1

local brandTitle = Instance.new("TextLabel", brandFrame)
brandTitle.Size = UDim2.new(1, 0, 0, 20)
brandTitle.Position = UDim2.new(0, 0, 0, 0)
brandTitle.BackgroundTransparency = 1
brandTitle.Text = "ZHENHUB"
brandTitle.TextColor3 = WHITE
brandTitle.Font = Enum.Font.GothamBold
brandTitle.TextSize = 16
brandTitle.TextXAlignment = Enum.TextXAlignment.Left

local brandSub = Instance.new("TextLabel", brandFrame)
brandSub.Size = UDim2.new(1, 0, 0, 12)
brandSub.Position = UDim2.new(0, 0, 0, 34)
brandSub.BackgroundTransparency = 1
brandSub.Text = "v1.6"
brandSub.TextColor3 = PINK_LIGHT
brandSub.Font = Enum.Font.Gotham
brandSub.TextSize = 9
brandSub.TextXAlignment = Enum.TextXAlignment.Left

local brandLine = Instance.new("Frame", brandFrame)
brandLine.Size = UDim2.new(0, 84, 0, 2)
brandLine.Position = UDim2.new(0, 0, 0, 24)
brandLine.BackgroundColor3 = PINK
brandLine.BorderSizePixel = 0
Instance.new("UICorner", brandLine).CornerRadius = UDim.new(1, 0)
end

-- Lock UI button
lockBtn = Instance.new("TextButton", mainOuter)
lockBtn.Size = UDim2.new(0, 34, 0, 34)
lockBtn.Position = UDim2.new(1, -76, 0, 6)
lockBtn.BackgroundColor3 = PINK_DARK
lockBtn.BackgroundTransparency = 0
lockBtn.BorderSizePixel = 0
lockBtn.Text = "🔓"
lockBtn.TextColor3 = WHITE
lockBtn.Font = Enum.Font.GothamBold
lockBtn.TextSize = 18
lockBtn.AutoButtonColor = false
lockBtn.ZIndex = 200
Instance.new("UICorner", lockBtn).CornerRadius = UDim.new(0, 8)

lockBtn.MouseButton1Click:Connect(function()
    State.uiLocked = not State.uiLocked
    lockBtn.Text = State.uiLocked and "🔒" or "🔓"
    if State.uiLocked then task.spawn(function()pcall(saveConfig)end) end
end)

-- Close button "-"
local closeBtn = Instance.new("TextButton", mainOuter)
closeBtn.Size = UDim2.new(0, 34, 0, 34)
closeBtn.Position = UDim2.new(1, -40, 0, 6)
closeBtn.BackgroundColor3 = PINK_DARK
closeBtn.BackgroundTransparency = 0
closeBtn.BorderSizePixel = 0
closeBtn.Text = "-"
closeBtn.TextColor3 = WHITE
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 26
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 200
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

closeBtn.MouseEnter:Connect(function()
    TS:Create(closeBtn,TweenInfo.new(0.1),{TextColor3=WHITE,BackgroundColor3=PINK}):Play()
end)
closeBtn.MouseLeave:Connect(function()
    TS:Create(closeBtn,TweenInfo.new(0.1),{TextColor3=WHITE,BackgroundColor3=PINK_DARK}):Play()
end)

-- ============================================================
-- MINI TOGGLE BUTTON
-- ============================================================
miniToggleBtn = Instance.new("TextButton", gui)
miniToggleBtn.Name = "ZHENHUBToggle"
miniToggleBtn.Size = UDim2.new(0, 140, 0, 45)
miniToggleBtn.Position = UDim2.new(0.5, -70, 0, 75)
miniToggleBtn.BackgroundColor3 = PINK_BG
miniToggleBtn.BackgroundTransparency = 0
miniToggleBtn.BorderSizePixel = 0
miniToggleBtn.Text = "ZHENHUB"
miniToggleBtn.TextColor3 = WHITE
miniToggleBtn.Font = Enum.Font.GothamBold
miniToggleBtn.TextSize = 18
miniToggleBtn.TextStrokeTransparency = 1
miniToggleBtn.TextStrokeColor3 = WHITE
miniToggleBtn.ZIndex = 20
miniToggleBtn.Visible = true
miniToggleBtn.AutoButtonColor = false
Instance.new("UICorner", miniToggleBtn).CornerRadius = UDim.new(1, 0)

local toggleStroke = Instance.new("UIStroke", miniToggleBtn)
toggleStroke.Thickness = 2.5
toggleStroke.Color = PINK

miniToggleBtn.MouseEnter:Connect(function()
    TS:Create(miniToggleBtn, TweenInfo.new(0.15), {BackgroundColor3 = PINK_DARK, TextColor3 = WHITE}):Play()
end)
miniToggleBtn.MouseLeave:Connect(function()
    TS:Create(miniToggleBtn, TweenInfo.new(0.15), {BackgroundColor3 = PINK_BG, TextColor3 = WHITE}):Play()
end)

-- Button to MOVE (drag). Open ONLY with a real tap (Activated),
-- so a camera pan or tapping the screen NEVER opens the panel.
miniToggleBtn.InputBegan:Connect(function(inp)
    if State.uiLocked then return end
    if inp.UserInputType~=Enum.UserInputType.MouseButton1 and inp.UserInputType~=Enum.UserInputType.Touch then return end
    _mvDrag=true;_mvMoved=false;_mvStart=inp.Position;_mvStartPos=miniToggleBtn.Position
    inp.Changed:Connect(function()
        if inp.UserInputState==Enum.UserInputState.End then _mvDrag=false end
    end)
end)
miniToggleBtn.InputChanged:Connect(function(inp)
    if State.uiLocked then return end
    if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then _mvInput=inp end
end)
UIS.InputChanged:Connect(function(inp)
    if State.uiLocked then return end
    if inp~=_mvInput or not _mvDrag then return end
    local dx=inp.Position.X-_mvStart.X
    local dy=inp.Position.Y-_mvStart.Y
    if math.abs(dx)>4 or math.abs(dy)>4 then _mvMoved=true end
    if _mvMoved then miniToggleBtn.Position=UDim2.new(_mvStartPos.X.Scale,_mvStartPos.X.Offset+dx,_mvStartPos.Y.Scale,_mvStartPos.Y.Offset+dy)end
end)
miniToggleBtn.Activated:Connect(function()
    if State.uiLocked then return end
    if _mvMoved then return end
    showGui()
end)

local _menuAnimId = 0
showGui = function()
    _menuAnimId = _menuAnimId + 1
    State.guiVisible = true
    miniToggleBtn.Visible = false
    mainOuter.Visible = true
    menuScale.Scale = 0.82
    TS:Create(menuScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
end

hideGui = function()
    _menuAnimId = _menuAnimId + 1
    local myId = _menuAnimId
    State.guiVisible = false
    TS:Create(menuScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.82}):Play()
    task.delay(0.16, function()
        if myId == _menuAnimId then
            mainOuter.Visible = false
            menuScale.Scale = 1
            miniToggleBtn.Visible = true
        end
    end)
end

closeBtn.MouseButton1Click:Connect(hideGui)

-- Content area
local applyRoseMode
do
local contentArea = Instance.new("Frame", mainOuter)
contentArea.Size = UDim2.new(1, -((SIDEBAR_W - 8)), 1, 0)
contentArea.Position = UDim2.new(0, (SIDEBAR_W - 8), 0, 0)
contentArea.BackgroundColor3 = PINK_LIGHT
contentArea.BorderSizePixel = 0
contentArea.ClipsDescendants = true
Instance.new("UICorner", contentArea).CornerRadius = UDim.new(0, 26)

local pageHolder = Instance.new("Frame", contentArea)
pageHolder.Size = UDim2.new(1, -10, 1, -18)
pageHolder.Position = UDim2.new(0, 5, 0, 9)
pageHolder.BackgroundTransparency = 1
pageHolder.BorderSizePixel = 0

-- TABS
local TAB_NAMES = {"Speed","Combat","Mechanics","Movement","Animations","Keybinds","Config"}
local tabPages = {}
local currentTab = "Speed"
local rowCounts = {}

local function buildPage()
    local p = Instance.new("ScrollingFrame", pageHolder)
    p.Size = UDim2.new(1, -2, 1, 0)
    p.Position = UDim2.new(0, 0, 0, 0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ClipsDescendants = true
    p.ScrollBarThickness = 0
    p.CanvasSize = UDim2.new(0, 0, 0, 0)
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    local ll = Instance.new("UIListLayout", p)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Padding = UDim.new(0, 5)
    local pd = Instance.new("UIPadding", p)
    pd.PaddingLeft = UDim.new(0, 8)
    pd.PaddingRight = UDim.new(0, 8)
    pd.PaddingTop = UDim.new(0, 8)
    pd.PaddingBottom = UDim.new(0, 30)
    return p
end

local function makeTopTab(label, idx, page)
    local b = Instance.new("TextButton", tabContainer)
    b.Size = UDim2.new(1, 0, 0, 42)
    b.BackgroundColor3 = PINK_DARK
    b.BackgroundTransparency = 0.3
    b.BorderSizePixel = 0
    b.Text = label
    b.TextColor3 = PINK_LIGHT
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.AutoButtonColor = false
    b.LayoutOrder = idx
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
    return b
end

-- Create pages for each tab
local allTabs = {}
for i, name in ipairs(TAB_NAMES) do
    local page = buildPage()
    page.Visible = (i == 1)
    tabPages[name] = page
    rowCounts[name] = 0
    local btn = makeTopTab(name, i, page)
    table.insert(allTabs, {btn=btn, page=page, name=name})
end

local function switchTab(name)
    currentTab = name
    for _, t in ipairs(allTabs) do
        t.page.Visible = (t.name == name)
        local isActive = (t.name == name)
        TS:Create(t.btn, TweenInfo.new(0.22), {
            BackgroundColor3 = isActive and PINK_LIGHT or PINK_DARK,
            BackgroundTransparency = isActive and 0 or 0.25,
            TextColor3 = isActive and PINK_DARK or PINK_LIGHT,
        }):Play()
    end
end

allTabs[1].btn.BackgroundColor3 = PINK_LIGHT
allTabs[1].btn.BackgroundTransparency = 0
allTabs[1].btn.TextColor3 = PINK_DARK

for _, t in ipairs(allTabs) do
    t.btn.MouseButton1Click:Connect(function() switchTab(t.name) end)
end

-- ============================================================
-- UI HELPERS
-- ============================================================
local function mkSect(tabName, txt)
    local page = tabPages[tabName]
    if not page then return end
    rowCounts[tabName] = (rowCounts[tabName] or 0) + 1
    local f = Instance.new("Frame", page)
    f.Size = UDim2.new(1, 0, 0, 28)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.LayoutOrder = rowCounts[tabName]
    local l = Instance.new("TextLabel", f)
    l.Size = UDim2.new(1, -10, 1, 0)
    l.Position = UDim2.new(0, 10, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = txt:upper()
    l.TextColor3 = PINK_DARK
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    local line = Instance.new("Frame", f)
    line.Size = UDim2.new(1, -20, 0, 2)
    line.Position = UDim2.new(0, 10, 1, -3)
    line.BackgroundColor3 = PINK_DARK
    line.BackgroundTransparency = 0.35
    line.BorderSizePixel = 0
    return f
end

local function mkRow(tabName, h)
    local page = tabPages[tabName]
    if not page then return end
    rowCounts[tabName] = (rowCounts[tabName] or 0) + 1
    local f = Instance.new("Frame", page)
    f.Size = UDim2.new(1, -2, 0, h or 40)
    f.BackgroundColor3 = PINK_LIGHT
    f.BorderSizePixel = 0
    f.LayoutOrder = rowCounts[tabName]
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    f.MouseEnter:Connect(function()
        TS:Create(f, TweenInfo.new(0.12), {BackgroundColor3 = PINK}):Play()
    end)
    f.MouseLeave:Connect(function()
        TS:Create(f, TweenInfo.new(0.12), {BackgroundColor3 = PINK_LIGHT}):Play()
    end)
    return f
end

local function mkLabel(row, txt)
    local l = Instance.new("TextLabel", row)
    l.Size = UDim2.new(0.55, 0, 1, 0)
    l.Position = UDim2.new(0, 10, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = txt
    l.TextColor3 = PINK_DARK
    l.Font = Enum.Font.GothamBold
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    return l
end

local function mkPill(row, offset)
    local pill = Instance.new("Frame", row)
    pill.Size = UDim2.new(0, 44, 0, 22)
    pill.Position = UDim2.new(1, -(offset or 54), 0.5, -11)
    pill.BackgroundColor3 = PINK_DARK
    pill.BorderSizePixel = 0
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
    local dot = Instance.new("Frame", pill)
    dot.Size = UDim2.new(0, 16, 0, 16)
    dot.Position = UDim2.new(0, 3, 0.5, -8)
    dot.BackgroundColor3 = PINK_LIGHT
    dot.BorderSizePixel = 0
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    return pill, dot
end

local function animPill(pill, dot, on)
    TS:Create(pill,TweenInfo.new(0.18,Enum.EasingStyle.Quad),{BackgroundColor3=on and PINK or PINK_DARK}):Play()
    TS:Create(dot,TweenInfo.new(0.18,Enum.EasingStyle.Back),{
        Position=on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8),
        BackgroundColor3=on and WHITE or PINK_LIGHT
    }):Play()
end

local function mkToggle(tabName, txt, defaultOn, cb)
    local row = mkRow(tabName, 40)
    mkLabel(row, txt)
    local pill, dot = mkPill(row, 54)
    local on = defaultOn or false
    local function sv(s)
        on=s
        animPill(pill,dot,s)
    end
    local clk = Instance.new("TextButton", pill)
    clk.Size = UDim2.new(1,0,1,0)
    clk.BackgroundTransparency = 1
    clk.Text = ""
    clk.Activated:Connect(function()
        on = not on
        sv(on)
        if cb then pcall(cb, on) end
        task.spawn(function() pcall(saveConfig) end)
    end)
    if defaultOn then sv(true) end

    local key = tabName.."_"..txt
    toggleStateSetters[key] = sv

    return sv
end

local function mkInputRow(tabName, label, default, onChange)
    local row = mkRow(tabName, 40)
    mkLabel(row, label)
    local tb = Instance.new("TextBox", row)
    tb.Size = UDim2.new(0, 55, 0, 26)
    tb.Position = UDim2.new(1, -62, 0.5, -13)
    tb.BackgroundColor3 = PINK_DARK
    tb.BorderSizePixel = 0
    tb.Text = tostring(default)
    tb.TextColor3 = WHITE
    tb.Font = Enum.Font.GothamBold
    tb.TextSize = 13
    tb.ClearTextOnFocus = false
    Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
    tb.Focused:Connect(function() tb.BackgroundColor3 = PINK end)
    tb.FocusLost:Connect(function()
        tb.BackgroundColor3 = PINK_DARK
        if onChange then local n = tonumber(tb.Text); if n then onChange(n) else tb.Text = tostring(default) end end
    end)
    return tb
end

local function mkKeybindRow(tabName, label, currentKey, onChanged, keyName)
    local row = mkRow(tabName, 40)
    mkLabel(row, label)
    local kbtn = Instance.new("TextButton", row)
    kbtn.Size = UDim2.new(0, 60, 0, 26)
    kbtn.Position = UDim2.new(1, -68, 0.5, -13)
    kbtn.BackgroundColor3 = PINK_DARK
    kbtn.BorderSizePixel = 0
    kbtn.Text = currentKey.Name:sub(1,7)
    kbtn.TextColor3 = WHITE
    kbtn.Font = Enum.Font.GothamBold
    kbtn.TextSize = 12
    Instance.new("UICorner", kbtn).CornerRadius = UDim.new(0, 5)
    local listening=false
    local lconn=nil
    local function stopL(key,isGamepad)
        listening=false
        if lconn then lconn:Disconnect();lconn=nil end
        kbtn.TextColor3=WHITE
        kbtn.BackgroundColor3=PINK_DARK
        if key then
            kbtn.Text=getKeyLabel(key,isGamepad)
            if onChanged then onChanged(key,isGamepad)end
            task.spawn(function()pcall(saveConfig)end)
        end
    end
    kbtn.MouseButton1Click:Connect(function()
        if listening then stopL(nil);return end
        listening=true
        kbtn.Text="···"
        kbtn.TextColor3=PINK_DARK
        kbtn.BackgroundColor3=PINK_LIGHT
        lconn=UIS.InputBegan:Connect(function(inp)
            if not listening then return end
            if not isBindableInput(inp)then return end
            if inp.KeyCode==Enum.KeyCode.Escape then stopL(nil);return end
            local isGamepad=isGamepadInput(inp)
            stopL(inp.KeyCode,isGamepad)
        end)
    end)
    if keyName then keybindBtnRefs[keyName]=kbtn end
    return kbtn
end

local function mkActionBtn(tabName, label, onClick)
    local row = mkRow(tabName, 44)
    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(0.9, 0, 0.8, 0)
    btn.Position = UDim2.new(0.05, 0, 0.1, 0)
    btn.BackgroundColor3 = PINK_DARK
    btn.BorderSizePixel = 0
    btn.Text = label
    btn.TextColor3 = WHITE
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseEnter:Connect(function() btn.BackgroundColor3 = PINK end)
    btn.MouseLeave:Connect(function() btn.BackgroundColor3 = PINK_DARK end)
    btn.Activated:Connect(function()
        if onClick then onClick() end
    end)
    return btn
end

-- ============================================================
-- ROSE MODE
-- ============================================================
applyRoseMode = function(on)
    local Lighting = game:GetService("Lighting")
    if on then
        Lighting.Ambient = Color3.fromRGB(168, 85, 247)
        Lighting.OutdoorAmbient = Color3.fromRGB(168, 85, 247)
        Lighting.Brightness = 2
        Lighting.ClockTime = 12
        Lighting.FogColor = Color3.fromRGB(168, 85, 247)
        Lighting.FogStart = 0
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        State.roseModeEnabled = true
    else
        Lighting.Ambient = Color3.fromRGB(127, 127, 127)
        Lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)
        Lighting.Brightness = 1
        Lighting.ClockTime = 14
        Lighting.FogColor = Color3.fromRGB(127, 127, 127)
        Lighting.FogStart = 0
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = true
        State.roseModeEnabled = false
    end
end

-- ============================================================
-- BUILD TABS
-- ============================================================

-- TAB: SPEED
mkSect("Speed","Speeds")
normalBox=mkInputRow("Speed","Normal Speed",State.normalSpeed,function(n)if n>0 and n<=500 then State.normalSpeed=n end end)
carryBox=mkInputRow("Speed","Carry Speed",State.carrySpeed,function(n)if n>0 and n<=500 then State.carrySpeed=n end end)
laggerBox=mkInputRow("Speed","Lagger 1 Speed",State.laggerSpeed,function(n)if n>0 and n<=500 then State.laggerSpeed=n end end)
laggerCarryBox=mkInputRow("Speed","Lagger 2 Speed",State.laggerCarrySpeed,function(n)if n>0 and n<=500 then State.laggerCarrySpeed=n end end)
aimbotSpeedBox=mkInputRow("Speed","Aimbot Speed",State.aimbotSpeed,function(n)if n>0 and n<=500 then State.aimbotSpeed=n end end)
batV2SpeedBox=mkInputRow("Speed","Bypass Aimbot Speed",State.batV2Speed,function(n)if n>0 and n<=500 then State.batV2Speed=n end end)
autoPlaySpeedBox=mkInputRow("Speed","Auto Play Speed",State.autoPlaySpeed,function(n)if n>0 and n<=500 then State.autoPlaySpeed=n end end)

-- TAB: COMBAT
mkSect("Combat","Bat / Aimbot")
setAutoSwing=mkToggle("Combat","Auto Swing",false,function(on)State.autoSwingEnabled=on end)
setBatCounter=mkToggle("Combat","Bat Counter",false,function(on)State.batCounterEnabled=on;if on then startBatCounter()else stopBatCounter()end end)
setTpBatVisual=mkToggle("Combat","TP Bat",false,function(on)
    tpBatEnabled=on
    if on then startTpBat() else stopTpBat() end
    task.spawn(function()pcall(saveConfig)end)
end)

mkSect("Combat","Defense")
setInfJump=mkToggle("Combat","Infinite Jump",false,function(on)State.infJumpEnabled=on end)
setAntiRag=mkToggle("Combat","Anti Ragdoll",false,function(on)State.antiRagdollEnabled=on;if on then startAntiRagdoll()else stopAntiRagdoll()end end)
setMedusaCounter=mkToggle("Combat","Medusa Counter",false,function(on)State.medusaCounterEnabled=on;if on then setupMedusaCounter(LP.Character)else stopMedusaCounter()end end)
setMedusaReset=mkToggle("Combat","Auto Reset Medusa",false,function(on)State.medusaResetEnabled=on end)

-- TAB: MECHANICS
mkSect("Mechanics","Auto Grab")
setInstaGrab=mkToggle("Mechanics","Auto Grab",false,function(on)
    Steal.AutoStealEnabled=on
    if on then pcall(startAutoSteal) else pcall(stopAutoSteal) end
end)

mkSect("Mechanics","Visual / Extra")
setFps=mkToggle("Mechanics","FPS Boost",false,function(on)State.fpsBoostEnabled=on;if on then pcall(applyFPSBoost)else pcall(function()local Lighting=game:GetService("Lighting");Lighting.Brightness=1;Lighting.ClockTime=14;Lighting.FogStart=0;Lighting.FogEnd=100000;Lighting.FogColor=Color3.fromRGB(127,127,127);Lighting.Ambient=Color3.fromRGB(127,127,127);Lighting.OutdoorAmbient=Color3.fromRGB(127,127,127);Lighting.GlobalShadows=true end)end end)
setStretchRez=mkToggle("Mechanics","Stretch Rez",false,function(on)State.stretchRezEnabled=on;Workspace.CurrentCamera.FieldOfView=on and 120 or 70 end)
setRoseMode=mkToggle("Mechanics","Rose Mode",false,function(on)applyRoseMode(on) end)

-- TAB: MOVEMENT
mkSect("Movement","Options")
setUnwalkToggle=mkToggle("Movement","Unwalk",false,function(on)State.unwalkEnabled=on;if on then startUnwalk()else stopUnwalk()end end)

do
    local row = mkRow("Movement", 40)
    mkLabel(row, "Auto TP Down")
    local pill, dot = mkPill(row, 54)
    local on = false
    local function sv(s) on=s; animPill(pill,dot,s) end
    local clk = Instance.new("TextButton", pill)
    clk.Size = UDim2.new(1,0,1,0)
    clk.BackgroundTransparency = 1
    clk.Text = ""
    clk.Activated:Connect(function()
        on = not on
        sv(on)
        State.autoTpEnabled = on
        if on ... (160 KB left)
