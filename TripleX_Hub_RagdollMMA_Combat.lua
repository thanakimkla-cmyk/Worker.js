--[[
    TripleX Hub | Ragdoll MMA (เกม "Combat" PlaceId 100580661895757) | Delta iOS  (v10)
    UI = AstraUI ตัวเดียวกับ TripleX_29 / Hub Ragdoll MMA เดิม

    v10: ความจำ AI (อัตราเข้าของท่า/คอมโบแยกตามคู่ต่อสู้ + ทายท่าต่อไปของศัตรู, บันทึก AI_Learn.json, จำวิธีเดิน)
         แผนตีลำตัวก่อนแล้วหาหัว (StaminaMax เป้า) · ดั้ม Grapple/พื้น/จับขาครบทุก key + ตัวบันทึกสถานะระหว่างสู้ (GrappleLog.txt)

    v9: แตะก้านคอสวนตอนศัตรูออกหมัด (หมัดที่ 2 ของ 1-2 สวนเกือบทุกครั้ง) · หลบหมัดแล้วสวนก้านคอ
        คอมโบ 1-2 / 1-2-ฮุก / 1-2-ก้านคอ / ต่อยลำตัว-ก้านคอ / เตะขา-ครอส-ก้านคอ ต่อท่าตอนท่าก่อนดึงกลับ

    v8: เดิน = แทนจอยของเกม (TouchInput.stick) 2 แบบแกน + ดันตัวด้วยฟิสิกส์ (push) · ดั้มโค้ดเดินจาก getgc
        สแกนเป้า (กันสูง/กันต่ำ/การ์ดแตก/มึน/ส่วนที่เจ็บสุด) เลือกจุดตี · เตะต่ำมา → กันต่ำ · Signature ใช้เมื่อเกจเต็ม
        Rocked ใช้เกณฑ์ ≥ 0.35 (v7 นับ 0.02 เป็นมึน) · เป้ายืนกันค้าง → Shot

    v7: ปรับตาม AI_Knowledge.txt จริง
        - เดิน: เกมไม่มี ControlModule → กด W/S ผ่าน TouchInput ของเกมเป็นวิธีแรก (MoveUp/MoveDown ใน CombatConfig.Keys)
        - เตะ: หัว = ไม่กดตัวปรับ, ลำตัว = BodyShot ค้าง, ขา = KickLegs ค้าง · ต่อยลำตัวด้วย BodyShot
        - ถีบ/โอเวอร์แฮนด์ = กดเตะ/สวิงค้าง (Hold), BackKnee = กดเตะหลังค้าง + S, เข่าใช้เฉพาะในคลินช์ (ClinchOnly), Sweep หลังจับขา
        - Signature ที่ติดตั้ง (ปุ่ม R) ใช้ระยะ Step.Ideal · ช็อตจากท่ายืนใช้ Shot (ClinchShot ใช้ในคลินช์)
        - ป้องกัน: หลบเป็นหลัก (Slip 4.5 สตามินา) กันเมื่อไม่ทัน/สตามินาไม่พอ ปล่อยการ์ดเร็ว (กันอยู่ regen เหลือ 35%) · จับขาเตะ (ทดลอง)

    v6: AI ต่อสู้
        - แก้ไม่เดินหาศัตรู: เดินได้ 4 วิธี (ControlModule / Humanoid:Move / MoveTo / กด W) สลับเองเมื่อตัวไม่ขยับ, รัศมีหาเป้า 18 → 40
        - แก้ไม่เตะ: เตะไม่ถูกเลือกเพราะท่าแขนได้สิทธิ์ก่อนเสมอ → สุ่มตาม "โอกาสเลือกเตะ" + เตะสูง (หัว) / เตะต่ำ (ขาข้างใกล้) + กดปุ่มสูง/ต่ำของเกมถ้าหาเจอ
        - รู้ทุกท่า: อ่านทุกท่าใน CombatConfig.Moves แล้วจัดประเภทเอง ท่าที่ config ไม่มีจะเรียนเวลาจริงจาก Move → HitFx
        - ป้องกัน: อ่านท่าที่เล็งมา แล้วหลบทิศที่เหมาะ (ตรง=ข้าง, ฮุก/เตะสูง=ก้ม, อัปเปอร์/เตะต่ำ/เข่า=ถอย) หรือกันถ้าไม่ทัน
        - เค้าเตอร์ช่วงศัตรูดึงท่ากลับ, ชิงตีก่อนถ้าท่าเราเร็วกว่า, จับล็อก (สวนเตะ/เป้ามึน/เป้าเหนื่อย/การ์ดแน่น), โดนจับ → Shove
        - สตามินา: เลือกท่าประหยัดเมื่อเหลือน้อย, ต่ำกว่าเกณฑ์ถอยพักจนฟื้น, ล็อกค่าฝั่ง client (ทดลอง)
        - ปุ่มดั้มความรู้ AI → AI_Knowledge.txt
    (v5 เดิม)
    UI = AstraUI ตัวเดียวกับ TripleX_29 / Hub Ragdoll MMA เดิม

    v5: ออโต้ต่อสู้เขียนใหม่ — เลือกท่า (ต่อย/ตี/เตะ/เข่า) ตามระยะจริงจากสูตรของเกม (CombatConfig.Moves + Combat.FighterAnim),
        กันเฉพาะท่าที่ถึงตัวเรา ถือเท่า Windup+Active, เป้าครอบคลุม Workspace.CareerTraining (ตัวที่ทำให้ v4 ขึ้น "ไม่มีเป้าในระยะ 5"),
        โหมดกดปุ่มจริงแบบสคริปต์ 2K (keypress/mouse1click) หรือส่ง Remote, UI = AstraUI เดิม (ผู้ใช้สั่งไม่ใช้ Prism) · แก้ข้อต่อเป็น AnimationConstraint (ยังไม่เคยรันในเกม)
    fix4: แก้ syntax error จริงของ v3 (เครื่องหมาย " ไม่ได้ escape ในสตริงการ์ด "แลกโค้ด" ทำให้ทั้งไฟล์คอมไพล์ไม่ผ่าน)
    fix2: ตรวจ writefile ครั้งเดียวตอนเริ่ม (โฟลเดอร์ -> ชื่อไฟล์แบนที่ root -> คลิปบอร์ด) ไม่เขียนแคช/ไฟล์ซ้ำเมื่อเขียนไม่ได้
    fix1: เพิ่มตัวแจ้งความผิดพลาดบนจอ + ตรวจที่ใส่ GUI หลายทาง + ห่อทั้งสคริปต์ด้วย xpcall (ยังไม่ได้รันจริง)

    v3 เปลี่ยนจาก v2:
      - Dump ซอร์ส: เขียนเป็นก้อน ๆ, ข้าม MeshData, ตรวจ decompile ที่คืนข้อความล้มเหลว, สำรองด้วยโครงโมดูล / getgc / bytecode (.luac), ปุ่มหยุด, ตัวกรองชื่อ
      - ต่อสู้: Auto Block / Auto Strike ใช้รูปแบบ args จาก Spy.txt (ค่า speed/quality เป็นมัธยฐานจาก log ยังไม่ calibrate)
      - Replay / Macro: จำ args ล่าสุดของ remote ทุกตัวแล้วยิงซ้ำ ใช้กับ Workout / Codes / Claim ที่ยังไม่รู้ความหมาย args
      - ที่ยังไม่ทำ: ล็อก HP/Stamina (server คุม), Fell, backtake/reartake/lockstep/hooks/pummel/lift (รอ CombatModules_001.lua), ฝึก/Career, แมตช์/บอท/Rank, ร้าน/Pass
      - v4 แท็บต่อสู้: เพิ่ม FightMode, Stance, Slip x4, GetUp (+Auto), Clinch, Takedown (ClinchShot), Drive, Release, Shove, Single, Slam, ลงพื้น, Taunt/Emote, ตัวอ่านค่า Stamina/Head/Rocked และบีบ speed ของ Strike ตาม CombatConfig (ยังไม่เคยรันในเกม)

    ยังไม่เคยรันในเกมจริง ไฟล์ที่เขียนอยู่ในโฟลเดอร์ TripleX_CombatGame ของ executor
]]

print("[TripleX CG] fix4: ไฟล์ถูกรัน (บรรทัดแรกสุด)")

local function __txPick()
    local cands = {}
    if typeof(gethui) == "function" then cands[#cands + 1] = function() return gethui() end end
    if typeof(get_hidden_gui) == "function" then cands[#cands + 1] = function() return get_hidden_gui() end end
    cands[#cands + 1] = function() return game:GetService("CoreGui") end
    cands[#cands + 1] = function()
        local lp = game:GetService("Players").LocalPlayer
        return lp and lp:WaitForChild("PlayerGui", 5)
    end
    for _, f in ipairs(cands) do
        local ok, c = pcall(f)
        if ok and typeof(c) == "Instance" then
            local probe = Instance.new("Folder")
            local okp = pcall(function() probe.Parent = c end)
            local good = okp and probe.Parent == c
            pcall(function() probe:Destroy() end)
            if good then return c end
        end
    end
    return nil
end

local function __txNotice(msg, dur, bad)
    if bad then warn("[TripleX CG] " .. tostring(msg)) else print("[TripleX CG] " .. tostring(msg)) end
    pcall(function()
        local c = __txPick()
        if not c then return end
        local sg = Instance.new("ScreenGui")
        sg.Name = "TripleXBoot"
        sg.ResetOnSpawn = false
        sg.IgnoreGuiInset = true
        sg.DisplayOrder = 2000001
        local l = Instance.new("TextLabel")
        l.Position = UDim2.fromOffset(12, 40)
        l.Size = UDim2.new(1, -24, 0, 0)
        l.AutomaticSize = Enum.AutomaticSize.Y
        l.BackgroundColor3 = bad and Color3.fromRGB(60, 0, 0) or Color3.fromRGB(0, 40, 0)
        l.BackgroundTransparency = 0.1
        l.TextColor3 = Color3.new(1, 1, 1)
        l.TextWrapped = true
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.Code
        l.TextSize = 14
        l.Text = "[TripleX CG] " .. tostring(msg)
        l.Parent = sg
        sg.Parent = c
        task.delay(dur or 8, function() pcall(function() sg:Destroy() end) end)
    end)
end

local __tx_ok, __tx_err = xpcall(function()

local env = (typeof(getgenv) == "function" and getgenv()) or _G
if type(env.__TripleXCG) == "function" then
    pcall(env.__TripleXCG)
    env.__TripleXCG = nil
    task.wait(0.05)
end

if not game:IsLoaded() then game.Loaded:Wait() end
__txNotice("v3 fix4 เริ่มรัน กำลังโหลด UI ...", 6)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local EXPECT_PLACE = 100580661895757
local FOLDER = "TripleX_CombatGame"
local ASTRA_URL = "https://gist.githubusercontent.com/arsyny1x/e07b2dc345cc8d8d4fc6094a836ba384/raw/0b3145982e6f4a428339ee2568ecc731f6211fbe/gistfile1.txt"
local BG_ID = 88242004934268
local ICON_ID = 92371931250593

local alive = true
local conns, cleanups = {}, {}
local function track(c) conns[#conns + 1] = c return c end
local wrapC = typeof(newcclosure) == "function" and newcclosure or function(f) return f end
local getHiddenGui = typeof(gethui) == "function" and gethui or (typeof(get_hidden_gui) == "function" and get_hidden_gui or nil)
local T0 = os.clock()

----------------------------------------------------------------
-- ไฟล์ / คลิปบอร์ด
----------------------------------------------------------------
local function ensureFolder()
    pcall(function()
        if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(FOLDER) then makefolder(FOLDER) end
    end)
end

local lastFile, lastText = "-", ""

-- ตรวจ writefile ครั้งเดียว: "folder" = เขียนใน TripleX_CombatGame/ ได้, "flat" = เขียนได้เฉพาะชื่อไฟล์ที่ root, "none" = เขียนไม่ได้เลย
local fsMode
local function probeFs()
    if fsMode then return fsMode end
    fsMode = "none"
    if typeof(writefile) ~= "function" then return fsMode end
    ensureFolder()
    if pcall(writefile, FOLDER .. "/_probe.txt", "ok") then
        fsMode = "folder"
    elseif pcall(writefile, "TripleX_probe.txt", "ok") then
        fsMode = "flat"
    end
    return fsMode
end

local function copyText(text)
    if typeof(setclipboard) == "function" then setclipboard(text) return true end
    if typeof(toclipboard) == "function" then toclipboard(text) return true end
    return false
end

-- เขียนไฟล์; ถ้าเขียนไม่ได้และไม่ใช่งาน dump ซอร์สหลายไฟล์ ให้คัดลอกลงคลิปบอร์ดแทน
local function writeOut(name, text)
    local mode = probeFs()
    local multi = name:find("^Source/") ~= nil
    if mode ~= "none" then
        local path = (mode == "folder") and (FOLDER .. "/" .. name) or ("TripleX_" .. (name:gsub("[/\\]", "_")))
        local ok, err = pcall(writefile, path, text)
        if ok then
            lastFile, lastText = path, text
            return true, path
        end
        lastText = text
        if multi then return false, tostring(err) end
    elseif multi then
        lastText = text
        return false, "executor เขียนไฟล์ไม่ได้ (writefile ใช้ไม่ได้)"
    end
    lastText = text
    if copyText(text) then
        lastFile = "(คลิปบอร์ด)"
        return true, "คัดลอกลงคลิปบอร์ดแทน เพราะเขียนไฟล์ไม่ได้ (" .. #text .. " ตัวอักษร)"
    end
    return false, "เขียนไฟล์ไม่ได้ และไม่มีคลิปบอร์ด"
end

----------------------------------------------------------------
-- โหลด AstraUI (เหมือน Hub Ragdoll MMA เดิม)
----------------------------------------------------------------
local function loadAstra()
    if typeof(loadstring) ~= "function" then return nil, "executor ไม่มี loadstring" end
    local cachePath = FOLDER .. "/astra_ui_cache.lua"
    local src, why
    local ok, res = pcall(game.HttpGet, game, ASTRA_URL)
    if ok and type(res) == "string" and #res > 1000 then
        src = res
    else
        why = "HttpGet ล้มเหลว: " .. tostring(ok and ("ได้ " .. type(res) .. (type(res) == "string" and (" ยาว " .. #res) or "")) or res)
        local reqf = (typeof(request) == "function" and request) or (typeof(http_request) == "function" and http_request)
            or (typeof(syn) == "table" and typeof(syn.request) == "function" and syn.request) or nil
        if reqf then
            local okr, r = pcall(reqf, { Url = ASTRA_URL, Method = "GET" })
            if okr and type(r) == "table" and type(r.Body) == "string" and #r.Body > 1000 then src = r.Body end
        end
        if not src then
            pcall(function()
                if typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(cachePath) then src = readfile(cachePath) end
            end)
            if not src then return nil, why .. " (และไม่มีแคชใน " .. cachePath .. ")" end
        end
    end
    if src == res and probeFs() == "folder" then
        pcall(writefile, cachePath, src)
    end
    local fn, cerr = loadstring(src)
    if not fn then return nil, "loadstring คอมไพล์ AstraUI ไม่ผ่าน: " .. tostring(cerr) end
    local ok2, lib = pcall(fn)
    if not ok2 then return nil, "รัน AstraUI error: " .. tostring(lib) end
    if lib == nil or lib == false then return nil, "AstraUI ไม่คืนค่า (ได้ " .. typeof(lib) .. ")" end
    return lib
end

local AstraUI, astraErr = loadAstra()
if not AstraUI then
    __txNotice("โหลด AstraUI ไม่สำเร็จ: " .. tostring(astraErr), 60, true)
    return
end

do
    local origCreateWindow = AstraUI.CreateWindow
    AstraUI.CreateWindow = function(self, config)
        config = config or {}
        local container = __txPick() or game:GetService("CoreGui")
        config.Parent = container
        local win = origCreateWindow(self, config)
        if win and win._screenGui then
            win._screenGui.DisplayOrder = math.random(100, 9999)
            win._screenGui.Name = "MKN_" .. math.random(1000, 99999)
            if win._screenGui.Parent ~= container then win._screenGui.Parent = container end
        end
        if _G and rawget and rawget(_G, "AstraUI") ~= nil then _G.AstraUI = nil end
        if win and type(win._connect) == "function" then
            local origConnect = win._connect
            win._connect = function(wSelf, signal, callback, owner)
                local safeCb = (type(callback) == "function") and wrapC(callback) or callback
                return origConnect(wSelf, signal, safeCb, owner)
            end
        end
        if win and type(win._fire) == "function" then
            local origFire = win._fire
            win._fire = function(wSelf, callback, label, ...)
                local cb = callback
                if type(callback) == "function" then
                    cb = wrapC(function(...)
                        if typeof(setthreadidentity) == "function" then
                            pcall(setthreadidentity, 8)
                        elseif typeof(setidentity) == "function" then
                            pcall(setidentity, 8)
                        end
                        return callback(...)
                    end)
                end
                return origFire(wSelf, cb, label, ...)
            end
        end
        return win
    end
end

local okWin, window = pcall(AstraUI.CreateWindow, AstraUI, {
    Title = "TripleX",
    Subtitle = "Ragdoll MMA (Combat)",
    HeaderVersion = "3.0-fix4",
    Size = UDim2.fromOffset(680, 430),
    ToggleKey = Enum.KeyCode.RightShift,
    Responsive = true,
    Resizable = true,
    Draggable = true,
    Discord = {
        Url = "https://shorturl.asia/bjhood",
        Copy = function(url)
            local link = url or "https://shorturl.asia/bjhood"
            if typeof(setclipboard) == "function" then setclipboard(link)
            elseif typeof(toclipboard) == "function" then toclipboard(link)
            else error("Clipboard not supported") end
        end,
    },
    Settings = {
        Copy = function(text)
            if typeof(setclipboard) == "function" then setclipboard(text)
            elseif typeof(toclipboard) == "function" then toclipboard(text)
            else error("Clipboard not supported") end
        end,
    },
    Theme = { CornerRadius = 12 },
    Localization = {
        Locale = "th-TH",
        Resolve = function(_, _, fallback) return fallback end,
    },
})
if not okWin then
    __txNotice("CreateWindow error: " .. tostring(window), 60, true)
    return
end
if not window then
    __txNotice("CreateWindow คืน nil", 60, true)
    return
end
__txNotice("สร้างหน้าต่างสำเร็จ กำลังสร้างแท็บ ...", 5)

local function notify(kind, title, content, dur)
    if window._destroyed then return end
    pcall(function()
        window:Notify({ Type = kind or "Info", Title = title or "", Content = content or "", Duration = dur or 3 })
    end)
end

-- พื้นหลังหน้าต่าง (รูปเดียวกับ TripleX_6)
pcall(function()
    local BG_IMAGE = "rbxassetid://" .. BG_ID
    local hooked = setmetatable({}, { __mode = "k" })
    local function apply(o)
        if o.Image == BG_IMAGE then return end
        local sz = o.AbsoluteSize
        if sz.X * sz.Y < 40000 then return end
        local has = o.Image ~= ""
        if not has then
            pcall(function() has = o.ImageContent.SourceType ~= Enum.ContentSourceType.None end)
        end
        if not has and o.Name ~= "Background" and o.Name ~= "Bg" then return end
        o.Image = BG_IMAGE
        o.ImageRectOffset = Vector2.zero
        o.ImageRectSize = Vector2.zero
        o.ScaleType = Enum.ScaleType.Stretch
        o.ImageTransparency = math.min(o.ImageTransparency, 0.2)
        pcall(function() o.ImageContent = Content.fromAssetId(BG_ID) end)
    end
    local function hook(o)
        if hooked[o] or not (o:IsA("ImageLabel") or o:IsA("ImageButton")) then return end
        hooked[o] = true
        pcall(apply, o)
        o:GetPropertyChangedSignal("Image"):Connect(function() pcall(apply, o) end)
        o:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() pcall(apply, o) end)
    end
    local gui = window._screenGui
    if gui then
        track(gui.DescendantAdded:Connect(hook))
        for _, o in ipairs(gui:GetDescendants()) do hook(o) end
    end
end)

-- ปุ่มลอย (ลากได้ / กดเพื่อเปิดปิดหน้าต่าง)
local floatGui
pcall(function()
    floatGui = Instance.new("ScreenGui")
    floatGui.Name = "MKN_" .. math.random(1000, 99999)
    floatGui.ResetOnSpawn = false
    floatGui.IgnoreGuiInset = true
    floatGui.DisplayOrder = 2000000
    pcall(function() if typeof(syn) == "table" and syn.protect_gui then syn.protect_gui(floatGui) end end)
    floatGui.Parent = __txPick() or game:GetService("CoreGui")

    local btn = Instance.new("ImageButton")
    btn.Name = "TripleXFloat"
    btn.AutoButtonColor = false
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.Size = UDim2.fromOffset(58, 58)
    btn.Position = UDim2.new(0, 12, 0.5, -29)
    btn.Image = "rbxassetid://" .. ICON_ID
    btn.ScaleType = Enum.ScaleType.Fit
    btn.Parent = floatGui

    local dragging, moved, dragStart, startPos = false, false, nil, nil
    local function isPointer(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end
    track(btn.InputBegan:Connect(function(i)
        if isPointer(i) then
            dragging, moved = true, false
            dragStart, startPos = i.Position, btn.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            if d.Magnitude > 6 then moved = true end
            if moved then
                btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end))
    track(UserInputService.InputEnded:Connect(function(i)
        if dragging and isPointer(i) then
            dragging = false
            if not moved and window._screenGui then
                window._screenGui.Enabled = not window._screenGui.Enabled
            end
        end
    end))
end)

----------------------------------------------------------------
-- ตัวแปลงค่าเป็นข้อความ (ใช้ทั้ง Spy และ Dump) — กัน cycle / จำกัดความลึก
----------------------------------------------------------------
local MAXKEYS = 80

local function sortedKeys(t)
    local ks = {}
    for k in pairs(t) do ks[#ks + 1] = k end
    table.sort(ks, function(a, b)
        local ta, tb = type(a), type(b)
        if ta ~= tb then return ta < tb end
        if ta == "number" or ta == "string" then return a < b end
        return tostring(a) < tostring(b)
    end)
    return ks
end

local function keyStr(k)
    if type(k) == "string" and k:match("^[%a_][%w_]*$") then return k end
    return "[" .. (type(k) == "string" and string.format("%q", k) or tostring(k)) .. "]"
end

local function scalar(v)
    local t = typeof(v)
    if t == "string" then
        local s = v
        if #s > 160 then s = s:sub(1, 160) .. "..." end
        return string.format("%q", s)
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "function" then
        return "<function>"
    elseif t == "Instance" then
        local ok, n = pcall(function() return v:GetFullName() end)
        return "<" .. tostring(v.ClassName) .. ":" .. (ok and n or "?") .. ">"
    end
    return t .. ":" .. tostring(v)
end

-- บรรทัดเดียว (ใช้กับอาร์กิวเมนต์ remote)
local function sline(v, depth, seen)
    if type(v) ~= "table" then return scalar(v) end
    if depth <= 0 or seen[v] then return "{...}" end
    seen[v] = true
    local parts, n = {}, 0
    for _, k in ipairs(sortedKeys(v)) do
        n += 1
        if n > 12 then parts[#parts + 1] = "..." break end
        parts[#parts + 1] = keyStr(k) .. "=" .. sline(v[k], depth - 1, seen)
    end
    seen[v] = nil
    return "{" .. table.concat(parts, ", ") .. "}"
end

-- หลายบรรทัด (ใช้กับ Dump โมดูล)
local function dumpValue(v, indent, depth, maxDepth, seen, out, prefix)
    if type(v) == "table" then
        if seen[v] then out[#out + 1] = indent .. prefix .. "<cycle>" return end
        local ks = sortedKeys(v)
        local idx
        pcall(function()
            local mt = getmetatable(v)
            if type(mt) == "table" and type(rawget(mt, "__index")) == "table" and rawget(mt, "__index") ~= v then
                idx = rawget(mt, "__index")
            end
        end)
        if depth >= maxDepth then
            out[#out + 1] = indent .. prefix .. "{ ... " .. #ks .. " keys }"
            return
        end
        seen[v] = true
        out[#out + 1] = indent .. prefix .. "{"
        local n = 0
        for _, k in ipairs(ks) do
            n += 1
            if n > MAXKEYS then
                out[#out + 1] = indent .. "  ... (+" .. (#ks - MAXKEYS) .. " keys)"
                break
            end
            dumpValue(v[k], indent .. "  ", depth + 1, maxDepth, seen, out, keyStr(k) .. " = ")
        end
        if idx then
            dumpValue(idx, indent .. "  ", depth + 1, maxDepth, seen, out, "__index = ")
        end
        out[#out + 1] = indent .. "}"
        seen[v] = nil
    else
        out[#out + 1] = indent .. prefix .. scalar(v)
    end
end

----------------------------------------------------------------
-- 1) Remote Spy (จับทุก remote: RemoteEvent / UnreliableRemoteEvent / RemoteFunction)
----------------------------------------------------------------
local spy = {
    on = false, buf = {}, last = {}, suppressed = {},
    watched = setmetatable({}, { __mode = "k" }),
    counts = {}, -- [path] = { out = n, inn = n, cls = "RemoteEvent" }
    rate = 0.2, include = {}, mute = {}, total = 0, autosave = false, lastSave = 0,
    inbound = true, outbound = true, quiet = true, showCaller = true, watchedCount = 0,
}
local SPY_MAX = 800
-- remote ที่ยิงถี่มาก (จากไฟล์ spy จริง: ScreenPos ทุก ~0.25-0.8 วิ) ให้ลดเสียงรบกวนเมื่อเปิด "ลดเสียงรบกวน"
local NOISY = { screenpos = 1.0 }

----------------------------------------------------------------
-- ตัวจำการยิงขาออกล่าสุดของ remote ทุกตัว (ใช้กับแท็บ Replay / Macro) ทำงานตลอด ไม่ต้องเปิด Spy
----------------------------------------------------------------
local rec = { last = {}, order = {}, cap = 200 }
local function recordOut(remote, args)
    local okp, path = pcall(function() return remote:GetFullName() end)
    if not okp then return end
    local e = rec.last[path]
    if not e then
        if #rec.order >= rec.cap then return end
        rec.order[#rec.order + 1] = path
    end
    rec.last[path] = { remote = remote, cls = remote.ClassName, args = args, srv = workspace:GetServerTimeNow(), n = (e and e.n or 0) + 1 }
end

local function parseList(s)
    local t = {}
    for part in string.gmatch(tostring(s or ""), "[^,]+") do
        local p = part:gsub("^%s+", ""):gsub("%s+$", "")
        if p ~= "" then t[#t + 1] = p:lower() end
    end
    return t
end

local function matchAny(list, name)
    local n = name:lower()
    for _, p in ipairs(list) do
        if n:find(p, 1, true) then return true end
    end
    return false
end

local function remotePath(remote)
    local ok, p = pcall(function() return remote:GetFullName() end)
    return ok and p or tostring(remote)
end

local function spyLog(dir, remote, args, rets)
    if not spy.on then return end
    local okName, name = pcall(function() return remote.Name end)
    if not okName then return end
    local path = remotePath(remote)
    local cls = "?"
    pcall(function() cls = remote.ClassName end)

    -- นับทุกครั้ง (ไม่ผ่านตัวกรอง) เพื่อให้แคตตาล็อกครบ
    local c = spy.counts[path]
    if not c then c = { out = 0, inn = 0, cls = cls } spy.counts[path] = c end
    if dir == "->" then c.out += 1 else c.inn += 1 end

    if dir == "->" and not spy.outbound then return end
    if dir == "<-" and not spy.inbound then return end
    if #spy.include > 0 and not matchAny(spy.include, name) then return end
    if #spy.mute > 0 and matchAny(spy.mute, name) then return end

    local key = dir .. path
    local now = os.clock()
    local rate = spy.rate
    if spy.quiet and NOISY[name:lower()] then rate = math.max(rate, NOISY[name:lower()]) end
    local lt = spy.last[key]
    if lt and now - lt < rate then
        spy.suppressed[key] = (spy.suppressed[key] or 0) + 1
        return
    end
    spy.last[key] = now
    local sup = spy.suppressed[key]
    spy.suppressed[key] = nil

    local parts = {}
    for i = 1, args.n do
        local ok, s = pcall(sline, args[i], 3, {})
        parts[i] = ok and s or "<?>"
    end
    local tag = cls == "RemoteFunction" and " (RF)" or (cls == "UnreliableRemoteEvent" and " (URE)" or "")
    local line = string.format("[%7.2f] %s %s%s(%s)", now - T0, dir, path, tag, table.concat(parts, ", "))
    if rets then
        local rp = {}
        for i = 1, rets.n do
            local ok, s = pcall(sline, rets[i], 3, {})
            rp[i] = ok and s or "<?>"
        end
        line = line .. "  => " .. (rets.n == 0 and "(ไม่มีค่าคืน)" or table.concat(rp, ", "))
    end
    if spy.showCaller and dir == "->" and typeof(getcallingscript) == "function" then
        local okc, cs = pcall(getcallingscript)
        if okc and typeof(cs) == "Instance" then
            local okn, cn = pcall(function() return cs:GetFullName() end)
            if okn then line = line .. "  @" .. cn end
        end
    end
    if sup then line = line .. "  [+" .. sup .. " ถูกกันถี่]" end
    spy.buf[#spy.buf + 1] = line
    spy.total += 1
    if #spy.buf > SPY_MAX then table.remove(spy.buf, 1) end
end

local function isRemoteEvt(r)
    local c = r.ClassName
    return c == "RemoteEvent" or c == "UnreliableRemoteEvent"
end

local function watchRemote(r)
    if spy.watched[r] then return end
    if isRemoteEvt(r) then
        spy.watched[r] = true
        spy.watchedCount += 1
        track(r.OnClientEvent:Connect(function(...)
            if spy.on then spyLog("<-", r, table.pack(...)) end
        end))
    elseif r.ClassName == "RemoteFunction" then
        spy.watched[r] = true
        spy.watchedCount += 1
        -- RemoteFunction ขาเข้า (OnClientInvoke) ยังไม่จับ: ไม่รู้ว่าเกมตั้ง callback ไว้หรือไม่
    end
end

local spyScanned = false
local function spyAttachInbound()
    if spyScanned then return end
    spyScanned = true
    task.spawn(function()
        local i = 0
        for _, d in ipairs(game:GetDescendants()) do
            i += 1
            if i % 1500 == 0 then task.wait() end
            pcall(watchRemote, d)
        end
        if typeof(getnilinstances) == "function" then
            pcall(function()
                for _, d in ipairs(getnilinstances()) do pcall(watchRemote, d) end
            end)
        end
    end)
    track(game.DescendantAdded:Connect(function(d) pcall(watchRemote, d) end))
end

-- ขาออก: hook __namecall ครั้งเดียวต่อเซสชัน (re-execute แค่เปลี่ยนฟังก์ชันปลายทาง)
local hookAvailable = typeof(hookmetamethod) == "function" and typeof(getnamecallmethod) == "function"
env.__TripleXCG_out = function(remote, args, rets) pcall(recordOut, remote, args) spyLog("->", remote, args, rets) end
if hookAvailable and not env.__TripleXCG_hooked then
    local ok = pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", wrapC(function(self, ...)
            local m = getnamecallmethod()
            if (m == "FireServer" or m == "InvokeServer") and typeof(self) == "Instance"
                and not (typeof(checkcaller) == "function" and checkcaller()) then
                local f = env.__TripleXCG_out
                if f then
                    if m == "FireServer" then
                        pcall(f, self, table.pack(...))
                    else
                        local args = table.pack(...)
                        local rets = table.pack(old(self, ...))
                        pcall(f, self, args, rets)
                        return table.unpack(rets, 1, rets.n)
                    end
                end
                if typeof(setnamecallmethod) == "function" then pcall(setnamecallmethod, m) end
            end
            return old(self, ...)
        end))
    end)
    if ok then env.__TripleXCG_hooked = true end
end

local function spyText(n)
    local s = math.max(1, #spy.buf - (n or #spy.buf) + 1)
    local out = {}
    for i = s, #spy.buf do out[#out + 1] = spy.buf[i] end
    return table.concat(out, "\n")
end

-- แคตตาล็อก: remote ทุกตัวในเกม + จำนวนครั้งที่เห็น (รวมตัวที่ยังไม่เคยถูกเรียก)
local function spyCatalog()
    local rows, seen = {}, {}
    for path, c in pairs(spy.counts) do
        seen[path] = true
        rows[#rows + 1] = { path = path, cls = c.cls, out = c.out, inn = c.inn }
    end
    for _, d in ipairs(game:GetDescendants()) do
        local c = d.ClassName
        if c == "RemoteEvent" or c == "UnreliableRemoteEvent" or c == "RemoteFunction" then
            local p = d:GetFullName()
            if not seen[p] then
                seen[p] = true
                rows[#rows + 1] = { path = p, cls = c, out = 0, inn = 0 }
            end
        end
    end
    table.sort(rows, function(a, b)
        if (a.out + a.inn) ~= (b.out + b.inn) then return (a.out + a.inn) > (b.out + b.inn) end
        return a.path < b.path
    end)
    local out = { "# แคตตาล็อก Remote  (เวลา " .. os.date("%Y-%m-%d %H:%M:%S") .. ")", "# คอลัมน์: ขาออก ขาเข้า ชนิด เส้นทาง   (0/0 = ยังไม่เคยเห็นขณะ Spy เปิด)" }
    for _, r in ipairs(rows) do
        out[#out + 1] = string.format("%6d %6d  %-22s %s", r.out, r.inn, r.cls, r.path)
    end
    out[#out + 1] = "# รวม " .. #rows .. " remote"
    return table.concat(out, "\n"), #rows
end


----------------------------------------------------------------
-- 2) Dump
----------------------------------------------------------------
local function combatFolder()
    return ReplicatedStorage:FindFirstChild("Combat")
end

local function moduleNames()
    local names = {}
    local cf = combatFolder()
    if cf then
        for _, c in ipairs(cf:GetChildren()) do
            if c:IsA("ModuleScript") then names[#names + 1] = c.Name end
        end
        table.sort(names)
    end
    if #names == 0 then names[1] = "(ไม่พบ ReplicatedStorage.Combat)" end
    return names
end

local PRESET = {
    "CombatConfig", "MatchConfig", "FightRules", "Strikes", "TrainingRules", "Workout", "Ground", "Grapple",
    "Footwork", "HitQuality", "Controls", "KeyBinds", "Referee", "Codes", "PerkRolls", "Tumbles", "FallTrace",
    "Ranked", "Poses", "PhysicsBody",
}

local function requireSafe(inst)
    local ok, res = pcall(require, inst)
    if ok then return true, res end
    return false, tostring(res)
end

local function dumpRemotes()
    local out = { "# Remotes / Bindables / ValueObjects  (เวลา " .. os.date("%Y-%m-%d %H:%M:%S") .. ")", "# PlaceId " .. tostring(game.PlaceId) }
    local n = 0
    for _, root in ipairs({ ReplicatedStorage, ReplicatedFirst }) do
        for _, d in ipairs(root:GetDescendants()) do
            local c = d.ClassName
            if c == "RemoteEvent" or c == "UnreliableRemoteEvent" or c == "RemoteFunction" or c == "BindableEvent" or c == "BindableFunction" then
                n += 1
                out[#out + 1] = string.format("%-16s %s", c, d:GetFullName())
            elseif d:IsA("ValueBase") then
                local okv, v = pcall(function() return d.Value end)
                n += 1
                out[#out + 1] = string.format("%-16s %s = %s", c, d:GetFullName(), okv and scalar(v) or "?")
            end
        end
    end
    out[#out + 1] = "# รวม " .. n .. " รายการ"
    return writeOut("Remotes.txt", table.concat(out, "\n"))
end

local function dumpModules(names, maxDepth, title)
    local cf = combatFolder()
    if not cf then return false, "ไม่พบ ReplicatedStorage.Combat" end
    local out = { "# " .. title .. "  (เวลา " .. os.date("%Y-%m-%d %H:%M:%S") .. ", depth " .. maxDepth .. ", สูงสุด " .. MAXKEYS .. " key/ตาราง)" }
    local found = 0
    for _, name in ipairs(names) do
        local inst = cf:FindFirstChild(name)
        if inst and inst:IsA("ModuleScript") then
            found += 1
            local ok, res = requireSafe(inst)
            out[#out + 1] = ""
            out[#out + 1] = "=== Combat." .. name .. "  [" .. (ok and typeof(res) or "require ล้มเหลว") .. "]"
            if ok then
                dumpValue(res, "", 0, maxDepth, {}, out, "")
            else
                out[#out + 1] = "  error: " .. tostring(res)
            end
            task.wait()
        end
    end
    if found == 0 then return false, "ไม่พบโมดูลที่ระบุ" end
    return writeOut("Modules.txt", table.concat(out, "\n"))
end

-- ดัชนีย่อ: ทุกโมดูล แสดงเฉพาะ key + ชนิด (หา hp/stamina/ฟังก์ชันหลักได้เร็ว)
local function dumpIndex()
    local cf = combatFolder()
    if not cf then return false, "ไม่พบ ReplicatedStorage.Combat" end
    local out = { "# ดัชนีโมดูล Combat  (เวลา " .. os.date("%Y-%m-%d %H:%M:%S") .. ")" }
    for _, name in ipairs(moduleNames()) do
        local inst = cf:FindFirstChild(name)
        if inst and inst:IsA("ModuleScript") then
            local ok, res = requireSafe(inst)
            if ok and type(res) == "table" then
                local parts = {}
                for _, k in ipairs(sortedKeys(res)) do
                    local v = res[k]
                    local tv = type(v)
                    local mark = tv == "function" and "()" or (tv == "table" and "{}" or "")
                    parts[#parts + 1] = tostring(k) .. mark
                    if #parts >= 120 then parts[#parts + 1] = "..." break end
                end
                out[#out + 1] = name .. ": " .. table.concat(parts, " ")
            else
                out[#out + 1] = name .. ": " .. (ok and ("<" .. typeof(res) .. ">") or ("require ล้มเหลว: " .. tostring(res)))
            end
            task.wait()
        end
    end
    return writeOut("ModuleIndex.txt", table.concat(out, "\n"))
end

local function walkTree(inst, depth, maxDepth, out, indent, cap)
    local kids = inst:GetChildren()
    local n = 0
    for _, k in ipairs(kids) do
        if #out >= cap then return end
        n += 1
        if n > 40 then
            out[#out + 1] = indent .. "... (+" .. (#kids - 40) .. " รายการ)"
            break
        end
        out[#out + 1] = indent .. k.Name .. "  [" .. k.ClassName .. "]"
        if depth < maxDepth and k.ClassName ~= "Terrain" and k.ClassName ~= "Camera" then
            walkTree(k, depth + 1, maxDepth, out, indent .. "  ", cap)
        end
    end
end

local function dumpWorkspace(maxDepth)
    local out = { "# Workspace  (เวลา " .. os.date("%Y-%m-%d %H:%M:%S") .. ", depth " .. maxDepth .. ")" }
    walkTree(workspace, 1, maxDepth, out, "  ", 6000)
    if #out >= 6000 then out[#out + 1] = "# ตัดที่ 6000 บรรทัด (ลด depth ถ้าต้องการให้ครบ)" end
    return writeOut("Workspace.txt", table.concat(out, "\n"))
end

local function attrLines(inst, label, out)
    local ok, a = pcall(function() return inst:GetAttributes() end)
    if not ok then return end
    local ks = sortedKeys(a)
    out[#out + 1] = "-- " .. label .. " attributes (" .. #ks .. ")"
    for _, k in ipairs(ks) do out[#out + 1] = "  " .. tostring(k) .. " = " .. scalar(a[k]) end
end

local function dumpPlayer()
    local out = { "# ผู้เล่น / GUI  (เวลา " .. os.date("%Y-%m-%d %H:%M:%S") .. ")" }
    out[#out + 1] = "PlaceId=" .. game.PlaceId .. "  JobId=" .. tostring(game.JobId) .. "  Players=" .. #Players:GetPlayers()
    attrLines(player, "LocalPlayer", out)
    attrLines(ReplicatedStorage, "ReplicatedStorage", out)
    attrLines(workspace, "Workspace", out)
    local ch = player.Character
    if ch then
        attrLines(ch, "Character", out)
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if hum then
            out[#out + 1] = string.format("Humanoid: Health=%s/%s WalkSpeed=%s JumpPower=%s", tostring(hum.Health), tostring(hum.MaxHealth), tostring(hum.WalkSpeed), tostring(hum.JumpPower))
        end
        local hrp = ch:FindFirstChild("HumanoidRootPart")
        if hrp then out[#out + 1] = "Root: " .. tostring(hrp.Position) end
    else
        out[#out + 1] = "(ยังไม่มี Character)"
    end
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        out[#out + 1] = "-- leaderstats"
        for _, v in ipairs(ls:GetChildren()) do
            local okv, val = pcall(function() return v.Value end)
            out[#out + 1] = "  " .. v.Name .. " = " .. (okv and scalar(val) or "?")
        end
    end
    local pg = player:FindFirstChildOfClass("PlayerGui")
    if pg then
        out[#out + 1] = "-- PlayerGui"
        for _, g in ipairs(pg:GetChildren()) do
            local en = ""
            pcall(function() if g:IsA("ScreenGui") then en = "  Enabled=" .. tostring(g.Enabled) end end)
            out[#out + 1] = "  " .. g.Name .. "  [" .. g.ClassName .. "]" .. en
            if #out < 800 then
                for _, c in ipairs(g:GetChildren()) do
                    out[#out + 1] = "      " .. c.Name .. "  [" .. c.ClassName .. "]"
                end
            end
        end
    end
    return writeOut("Player.txt", table.concat(out, "\n"))
end
----------------------------------------------------------------
-- 2b) Dump ซอร์สสคริปต์ (decompile) + โครงฟังก์ชันของโมดูล
----------------------------------------------------------------
local CAP = {
    decompile = typeof(decompile) == "function",
    bytecode = typeof(getscriptbytecode) == "function",
    getscripts = typeof(getscripts) == "function",
    loaded = typeof(getloadedmodules) == "function",
    getconstants = (typeof(debug) == "table" and typeof(debug.getconstants) == "function") or typeof(getconstants) == "function",
    getprotos = (typeof(debug) == "table" and typeof(debug.getprotos) == "function") or typeof(getprotos) == "function",
    getupvalues = (typeof(debug) == "table" and typeof(debug.getupvalues) == "function") or typeof(getupvalues) == "function",
    getgc = typeof(getgc) == "function",
}

local function isCodeInst(d)
    local c = d.ClassName
    return c == "LocalScript" or c == "ModuleScript" or c == "Script"
end

local srcOpt = {
    split = false, structFallback = true, timeout = 12, progress = "",
    skipMesh = true, bytecode = true, useGc = false, filter = {}, running = false,
}

local function fullNameOf(inst)
    local ok, n = pcall(function() return inst:GetFullName() end)
    return ok and n or tostring(inst)
end

local function trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function ensureDir(dir)
    pcall(function()
        if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(dir) then makefolder(dir) end
    end)
end

-- MeshData คือโมดูลข้อมูลโพลิกอนจำนวนมาก (ทำให้ไฟล์ Source ของ ReplicatedStorage ใหญ่ ~15MB) ข้ามเป็นค่าเริ่มต้น
local function collect(root, list, seen)
    for _, d in ipairs(root:GetDescendants()) do
        if isCodeInst(d) and not seen[d] then
            if not (srcOpt.skipMesh and fullNameOf(d):find(".MeshData.", 1, true)) then
                seen[d] = true
                list[#list + 1] = d
            end
        end
    end
end

local function safeName(path)
    return (path:gsub("[^%w%._%-]", "_"):sub(1, 150))
end

-- decompile พร้อม timeout กันค้าง
local function tryDecompile(inst, timeout)
    if not CAP.decompile then return nil, "executor ไม่มี decompile" end
    local done, res, err = false, nil, nil
    task.spawn(function()
        local ok, r = pcall(decompile, inst)
        if ok then res = r else err = tostring(r) end
        done = true
    end)
    local t0 = os.clock()
    while not done and os.clock() - t0 < (timeout or 12) do task.wait(0.05) end
    if not done then return nil, "decompile หมดเวลา" end
    if err then return nil, err end
    if type(res) ~= "string" or res == "" then return nil, "decompile ได้ค่าว่าง" end
    -- executor บางตัวคืนข้อความแจ้งล้มเหลวเป็นสตริงปกติ: ถือว่าไม่ได้ซอร์ส
    local head = res:sub(1, 200):lower()
    if #res < 24 or head:find("failed to decompile", 1, true) or head:find("decompilation failed", 1, true)
        or head:find("decompile error", 1, true) or head:find("unable to decompile", 1, true) then
        return nil, "decompile คืนข้อความล้มเหลว: " .. res:sub(1, 80)
    end
    return res
end

-- ข้อมูลฟังก์ชันเมื่อไม่มีซอร์ส: บรรทัด ชื่อ จำนวนพารามิเตอร์ และสตริงค่าคงที่
local function fnInfo(f)
    local parts = {}
    local ok2, _, l, n = pcall(debug.info, f, "sln")
    if ok2 then parts[#parts + 1] = "line=" .. tostring(l) .. (n and n ~= "" and (" name=" .. tostring(n)) or "") end
    local ok3, np = pcall(debug.info, f, "a")
    if ok3 and np then parts[#parts + 1] = "params=" .. tostring(np) end
    local gc = (typeof(debug) == "table" and debug.getconstants) or getconstants
    if gc then
        local ok4, cs = pcall(gc, f)
        if ok4 and type(cs) == "table" then
            local strs = {}
            for _, v in pairs(cs) do
                if type(v) == "string" and #v > 1 and #v < 60 then strs[#strs + 1] = string.format("%q", v) end
                if #strs >= 30 then break end
            end
            if #strs > 0 then parts[#parts + 1] = "const={" .. table.concat(strs, ",") .. "}" end
        end
    end
    return table.concat(parts, " ")
end

-- โครงของโมดูลเมื่อ decompile ไม่ได้ (ใช้ได้กับ ModuleScript เท่านั้น)
local function structureOf(inst)
    local ok, res = pcall(require, inst)
    if not ok then return "-- require ล้มเหลว: " .. tostring(res) end
    local out = { "-- (โครงโมดูล จาก require; ไม่ใช่ซอร์สจริง)  type=" .. typeof(res) }
    if type(res) == "table" then
        local n = 0
        for _, k in ipairs(sortedKeys(res)) do
            n += 1
            if n > 150 then out[#out + 1] = "-- ... ตัดที่ 150 key" break end
            local v = res[k]
            if type(v) == "function" then
                out[#out + 1] = keyStr(k) .. " = function  -- " .. fnInfo(v)
            elseif type(v) == "table" then
                out[#out + 1] = keyStr(k) .. " = { ... " .. #sortedKeys(v) .. " keys }"
            else
                out[#out + 1] = keyStr(k) .. " = " .. scalar(v)
            end
        end
    elseif type(res) == "function" then
        out[#out + 1] = "function  -- " .. fnInfo(res)
    else
        out[#out + 1] = scalar(res)
    end
    return table.concat(out, "\n")
end

-- ดัชนีฟังก์ชันใน memory แยกตามสคริปต์เจ้าของ (ใช้เมื่อเปิด "ใช้ getgc" เท่านั้น: หนักบนมือถือ)
local gcIndex = nil
local function buildGcIndex()
    gcIndex = {}
    if not CAP.getgc then return end
    local okg, all = pcall(getgc, false)
    if not okg or type(all) ~= "table" then return end
    for i, f in ipairs(all) do
        if i % 4000 == 0 then task.wait() end
        if type(f) == "function" then
            local skip = false
            if typeof(isexecutorclosure) == "function" then
                local okx, isx = pcall(isexecutorclosure, f)
                skip = okx and isx == true
            end
            if not skip then
                local oke, s = pcall(function() return getfenv(f).script end)
                if oke and typeof(s) == "Instance" then
                    local l = gcIndex[s]
                    if not l then l = {} gcIndex[s] = l end
                    if #l < 300 then l[#l + 1] = f end
                end
            end
        end
    end
end

local function gcStructure(inst)
    local fns = gcIndex and gcIndex[inst]
    if not fns or #fns == 0 then return nil end
    local out = { "-- (โครงจากฟังก์ชันใน memory ผ่าน getgc ไม่ใช่ซอร์สจริง) ฟังก์ชัน " .. #fns }
    for i, f in ipairs(fns) do out[#out + 1] = ("fn#%d  -- %s"):format(i, fnInfo(f)) end
    return table.concat(out, "\n")
end

-- เมื่อ decompile ไม่ได้: โครงโมดูล / getgc / (ไม่มีอะไรเลย = fail)
local function fallbackText(inst, err)
    local parts = { "-- decompile: " .. tostring(err) }
    if inst.ClassName == "ModuleScript" and srcOpt.structFallback then
        parts[#parts + 1] = structureOf(inst)
    end
    if srcOpt.useGc then
        local g = gcStructure(inst)
        if g then parts[#parts + 1] = g end
    end
    return table.concat(parts, "\n"), (#parts > 1) and "struct" or "fail"
end

-- bytecode ดิบ (.luac) ไว้ถอดนอกเกมด้วยเครื่องมือภายนอก เมื่อ decompile ของ executor ใช้ไม่ได้
local function exportBytecode(inst, path)
    if typeof(getscriptbytecode) ~= "function" then return false, "executor ไม่มี getscriptbytecode" end
    if probeFs() ~= "folder" then return false, "เขียนไฟล์ในโฟลเดอร์ไม่ได้" end
    local ok, bc = pcall(getscriptbytecode, inst)
    if not ok or type(bc) ~= "string" or #bc == 0 then return false, tostring(bc) end
    ensureFolder()
    ensureDir(FOLDER .. "/Source")
    ensureDir(FOLDER .. "/Source/bytecode")
    local file = FOLDER .. "/Source/bytecode/" .. safeName(path) .. ".luac"
    local ok2, err = pcall(writefile, file, bc)
    if not ok2 then return false, tostring(err) end
    return true, file
end

local SRC_SCOPES = {
    "Combat modules (ReplicatedStorage.Combat)",
    "ReplicatedStorage ทั้งหมด",
    "PlayerScripts (StarterPlayerScripts ที่รันอยู่)",
    "PlayerScripts เฉพาะที่เกี่ยวกับต่อสู้/เมนู/ร้าน (คีย์เวิร์ด)",
    "PlayerGui + Backpack",
    "Workspace (สคริปต์ฝั่ง client เท่านั้น)",
    "ทุกสคริปต์ที่ executor เห็น (getscripts + getloadedmodules)",
}
local SRC_KEYS = { "CombatModules", "ReplicatedStorage", "PlayerScripts", "PlayerScriptsKeyword", "PlayerGui", "Workspace", "AllScripts" }
-- ชื่อสคริปต์ PlayerScripts ที่เห็นใน Spy.txt: FighterController, TouchControls, ScreenPos (ที่เหลือเป็นคีย์เวิร์ดกว้าง ๆ ตามชื่อ remote/โมดูลของเกม)
local SRC_KEYWORDS = {
    "fighter", "touch", "control", "combat", "strike", "block", "grapple", "ground", "workout", "train", "career",
    "coach", "store", "shop", "perk", "pass", "code", "playtime", "bout", "match", "rank", "league", "spar",
    "bag", "gym", "emote", "walkout", "screenpos", "input", "hud",
}

local function scopeIndex(scope)
    for i, s in ipairs(SRC_SCOPES) do if s == scope then return i end end
    return 1
end

local function scopeList(scope)
    local list, seen = {}, {}
    local idx = scopeIndex(scope)
    if idx == 1 then
        local cf = combatFolder()
        if cf then collect(cf, list, seen) end
    elseif idx == 2 then
        collect(ReplicatedStorage, list, seen)
        collect(ReplicatedFirst, list, seen)
    elseif idx == 3 or idx == 4 then
        local ps = player:FindFirstChild("PlayerScripts") or player:WaitForChild("PlayerScripts", 3)
        if ps then collect(ps, list, seen) end
        if #list == 0 then
            -- สำรอง: ต้นฉบับใน StarterPlayerScripts (ถ้า client มองเห็น)
            local sp = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
            if sp then collect(sp, list, seen) end
        end
    elseif idx == 5 then
        local pg = player:FindFirstChildOfClass("PlayerGui")
        if pg then collect(pg, list, seen) end
        local bp = player:FindFirstChildOfClass("Backpack")
        if bp then collect(bp, list, seen) end
        if player.Character then collect(player.Character, list, seen) end
    elseif idx == 6 then
        collect(workspace, list, seen)
    else
        local function add(s)
            if typeof(s) == "Instance" and not seen[s] and not (srcOpt.skipMesh and fullNameOf(s):find(".MeshData.", 1, true)) then
                seen[s] = true
                list[#list + 1] = s
            end
        end
        if CAP.getscripts then pcall(function() for _, s in ipairs(getscripts()) do add(s) end end) end
        if CAP.loaded then pcall(function() for _, s in ipairs(getloadedmodules()) do add(s) end end) end
        if typeof(getnilinstances) == "function" then
            pcall(function() for _, s in ipairs(getnilinstances()) do if isCodeInst(s) then add(s) end end end)
        end
        collect(game, list, seen)
    end
    -- ตัวกรองชื่อ: ถ้าผู้ใช้พิมพ์ใช้ของผู้ใช้ ไม่งั้นขอบเขตคีย์เวิร์ดใช้ชุดคีย์เวิร์ดมาตรฐาน
    local words = srcOpt.filter
    if #words == 0 and idx == 4 then words = SRC_KEYWORDS end
    if #words > 0 then
        local kept = {}
        for _, inst in ipairs(list) do
            if matchAny(words, fullNameOf(inst)) then kept[#kept + 1] = inst end
        end
        list = kept
    end
    table.sort(list, function(a, b) return fullNameOf(a) < fullNameOf(b) end)
    return list
end

-- ตัวเขียนไฟล์แบบแบ่งก้อน (~900KB ต่อไฟล์) กันกินแรมและกันไฟล์ใหญ่เกินจนเขียนไม่สำเร็จบนมือถือ
local function newSink(key)
    local s = { n = 0, buf = {}, size = 0, files = {} }
    function s:flush()
        if #self.buf == 0 then return true end
        self.n += 1
        local name = ("Source/%s_%03d.lua"):format(key, self.n)
        local ok, msg = writeOut(name, table.concat(self.buf))
        self.buf, self.size = {}, 0
        if ok then self.files[#self.files + 1] = msg end
        return ok, msg
    end
    function s:add(text)
        self.buf[#self.buf + 1] = text
        self.size += #text
        if self.size >= 900000 then return self:flush() end
        return true
    end
    return s
end

local function dumpSource(scope)
    if srcOpt.running then return false, "กำลัง dump อยู่" end
    srcOpt.running = true
    gcIndex = nil
    local okRun, a, b = pcall(function()
        local list = scopeList(scope)
        if #list == 0 then
            return false, "ไม่พบสคริปต์ในขอบเขต/ตัวกรองนี้ (PlayerScripts=" .. tostring(player:FindFirstChild("PlayerScripts") ~= nil) .. ")"
        end
        if probeFs() == "none" then return false, "executor เขียนไฟล์ไม่ได้ (writefile ใช้ไม่ได้) dump ซอร์สหลายไฟล์ไม่ได้ ใช้ \"Dump สคริปต์นี้\" ทีละตัวแล้วคัดลอกแทน" end
        ensureFolder()
        ensureDir(FOLDER .. "/Source")
        local key = SRC_KEYS[scopeIndex(scope)]
        if srcOpt.useGc then
            srcOpt.progress = "สร้างดัชนี getgc ..."
            buildGcIndex()
        end
        local sink = newSink(key)
        local index = { "# ดัชนี  " .. scope }
        local failed = {}
        local nSrc, nStruct, nFail, nServer, nBc = 0, 0, 0, 0, 0
        local header = "-- Source dump: " .. scope .. "\n-- เวลา " .. os.date("%Y-%m-%d %H:%M:%S") .. "  สคริปต์ " .. #list
            .. " ตัว\n-- decompile=" .. tostring(CAP.decompile) .. " (ผล decompile ไม่ใช่ซอร์สต้นฉบับ)"
        if not srcOpt.split then sink:add(header) end
        local aborted = false
        for i, inst in ipairs(list) do
            if not srcOpt.running then aborted = true break end
            local path = fullNameOf(inst)
            srcOpt.progress = ("%s  %d/%d  %s"):format(key, i, #list, inst.Name)
            local text, how
            local src, err = tryDecompile(inst, srcOpt.timeout)
            if src then
                text, how = src, "decompile"
            elseif inst.ClassName == "Script" then
                text, how = "-- ไม่มีซอร์ส (" .. tostring(err) .. ")", "none"
            else
                text, how = fallbackText(inst, err)
            end
            local bcNote = ""
            if how ~= "decompile" and how ~= "none" and srcOpt.bytecode then
                local okb, info = exportBytecode(inst, path)
                if okb then nBc += 1 bcNote = " bytecode=" .. info else bcNote = " bytecode-ไม่ได้:" .. tostring(info) end
                text = text .. "\n-- " .. bcNote
            end
            if how == "decompile" then nSrc += 1
            elseif how == "struct" then nStruct += 1
            elseif how == "none" then nServer += 1
            else nFail += 1 end
            if how ~= "decompile" then failed[#failed + 1] = path .. "  (" .. tostring(err) .. ")" end
            index[#index + 1] = ("%-9s %-12s %s%s"):format(how, inst.ClassName, path, bcNote)
            local block = "\n\n-- ===== " .. path .. " [" .. inst.ClassName .. "] (" .. how .. ") =====\n" .. text
            if srcOpt.split then
                local okw, msg = writeOut("Source/" .. safeName(path) .. ".lua", "-- " .. path .. " [" .. inst.ClassName .. "] (" .. how .. ")\n" .. text)
                if not okw then return false, "เขียนไฟล์ไม่สำเร็จ: " .. tostring(msg) end
            else
                local okw, msg = sink:add(block)
                if not okw then return false, "เขียนไฟล์ไม่สำเร็จ: " .. tostring(msg) end
            end
            if i % 3 == 0 then task.wait() end
        end
        if not srcOpt.split then
            local okf, msg = sink:flush()
            if not okf then return false, "เขียนไฟล์ไม่สำเร็จ: " .. tostring(msg) end
        end
        local summary = ("decompile ได้ %d | เหลือแค่โครง %d | ไม่ได้ %d | Script ฝั่ง server %d | bytecode เซฟ %d | รวม %d%s"):format(
            nSrc, nStruct, nFail, nServer, nBc, #list, aborted and " | หยุดกลางทาง" or "")
        local okI = writeOut("SourceIndex_" .. key .. ".txt", summary .. "\n" .. table.concat(index, "\n")
            .. (#failed > 0 and ("\n\n# ที่ไม่ได้ซอร์สจริง\n" .. table.concat(failed, "\n")) or ""))
        if not okI then return false, "เขียนดัชนีไม่สำเร็จ" end
        if srcOpt.split then return true, "โฟลเดอร์ " .. FOLDER .. "/Source (" .. summary .. ")" end
        return true, table.concat(sink.files, ", ") .. " (" .. summary .. ")"
    end)
    srcOpt.running = false
    srcOpt.progress = ""
    if not okRun then return false, tostring(a) end
    return a, b
end

local function resolvePath(p)
    p = trim(p)
    if p == "" then return nil end
    local segs = {}
    for seg in string.gmatch(p, "[^%.]+") do segs[#segs + 1] = seg end
    local cur = (segs[1] == "PlayerScripts" or segs[1] == "PlayerGui") and player or game
    for _, seg in ipairs(segs) do
        cur = cur and cur:FindFirstChild(seg)
        if not cur then return nil end
    end
    return cur
end

-- ซอร์สสคริปต์เดี่ยวตามเส้นทาง เช่น ReplicatedStorage.Combat.Strikes หรือ PlayerScripts.FighterController
local function dumpOneScript(path)
    local inst = resolvePath(path)
    if not inst or inst == game or not isCodeInst(inst) then
        return false, "ไม่พบสคริปต์ตามเส้นทางนี้ (พิมพ์ เช่น PlayerScripts.FighterController หรือ ReplicatedStorage.Combat.Strikes)"
    end
    local full = fullNameOf(inst)
    local src, err = tryDecompile(inst, srcOpt.timeout)
    local text
    if src then
        text = "-- " .. full .. " (decompile)\n" .. src
    else
        local fb, how = fallbackText(inst, err)
        text = "-- " .. full .. " (" .. how .. ")\n" .. fb
        if srcOpt.bytecode and inst.ClassName ~= "Script" then
            local okb, info = exportBytecode(inst, full)
            text = text .. "\n-- bytecode: " .. (okb and info or ("ไม่ได้: " .. tostring(info)))
        end
        if how == "fail" and not (srcOpt.bytecode and CAP.bytecode) then
            return false, tostring(err)
        end
    end
    return writeOut("Script_" .. safeName(full):sub(1, 80) .. ".lua", text)
end

----------------------------------------------------------------
-- 3) ภาพ & FPS (ฝั่งเรา คืนค่าได้)
----------------------------------------------------------------
local FXC = {
    ParticleEmitter = true, Trail = true, Beam = true, Smoke = true, Fire = true, Sparkles = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
}
local POST = { BlurEffect = true, BloomEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true }

local fx = { on = false, saved = setmetatable({}, { __mode = "k" }), busy = false, post = false, postSaved = setmetatable({}, { __mode = "k" }), shadows = nil, count = 0 }

local function fxSweep()
    if fx.busy then return end
    fx.busy = true
    local i = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        i += 1
        if i % 800 == 0 then task.wait() end
        if FXC[d.ClassName] then
            local ok, en = pcall(function() return d.Enabled end)
            if ok and en == true then
                fx.saved[d] = true
                fx.count += 1
                pcall(function() d.Enabled = false end)
            end
        end
    end
    fx.busy = false
end

local function fxRestore()
    for d in pairs(fx.saved) do
        if d.Parent then pcall(function() d.Enabled = true end) end
    end
    table.clear(fx.saved)
    fx.count = 0
end

local function postApply(on)
    if on then
        for _, e in ipairs(Lighting:GetChildren()) do
            if POST[e.ClassName] and e.Enabled then
                fx.postSaved[e] = true
                e.Enabled = false
            end
        end
        if fx.shadows == nil then fx.shadows = Lighting.GlobalShadows end
        Lighting.GlobalShadows = false
    else
        for e in pairs(fx.postSaved) do
            if e.Parent then pcall(function() e.Enabled = true end) end
        end
        table.clear(fx.postSaved)
        if fx.shadows ~= nil then
            Lighting.GlobalShadows = fx.shadows
            fx.shadows = nil
        end
    end
end

----------------------------------------------------------------
-- 4) Anti-AFK
----------------------------------------------------------------
local afk = { on = false }
track(player.Idled:Connect(function()
    if not afk.on then return end
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end))

----------------------------------------------------------------
-- UI  (หมวดซ้ายมือ: ภาพรวม / ใช้งานได้ตอนนี้ / ยังทำไม่ได้ / Interface)
----------------------------------------------------------------
pcall(function() window:Search({ Placeholder = "Search", Icon = "search" }) end)

local CAT_OV, CAT_OK, CAT_NO, CAT_IF = "ภาพรวม", "ใช้งานได้ตอนนี้", "ยังทำไม่ได้ (รอข้อมูล)", "Interface"
local T = {
    overview = window:Tab({ Id = "overview", Name = "ภาพรวม", Category = CAT_OV, Icon = "house" }),
    spy = window:Tab({ Id = "spy", Name = "Remote Spy", Category = CAT_OK, Icon = "activity" }),
    dump = window:Tab({ Id = "dump", Name = "Dump ข้อมูลเกม", Category = CAT_OK, Icon = "briefcase" }),
    src = window:Tab({ Id = "src", Name = "Dump ซอร์สสคริปต์", Category = CAT_OK, Icon = "code" }),
    visual = window:Tab({ Id = "visual", Name = "ภาพ & FPS", Category = CAT_OK, Icon = "sparkles" }),
    fight = window:Tab({ Id = "fight", Name = "ต่อสู้", Category = CAT_OK, Icon = "shield-alert" }),
    replay = window:Tab({ Id = "replay", Name = "Replay / Macro", Category = CAT_OK, Icon = "rotate-ccw" }),
    train = window:Tab({ Id = "no-train", Name = "ฝึก / Career", Category = CAT_NO, Icon = "trophy" }),
    match = window:Tab({ Id = "no-match", Name = "แมตช์ / บอท / Rank", Category = CAT_NO, Icon = "navigation" }),
    shop = window:Tab({ Id = "no-shop", Name = "ร้าน / Pass / โค้ด", Category = CAT_NO, Icon = "shopping-bag" }),
    prefs = window:Tab({ Id = "settings", Name = "Preferences", Category = CAT_IF, Icon = "settings" }),
}

-- ===== ภาพรวม =====
local placeOk = game.PlaceId == EXPECT_PLACE
local cardPlace = T.overview:Card({ Title = "เกม", Value = placeOk and "ตรงกับ Combat" or "PlaceId ไม่ตรง", Description = "คาดหวัง " .. EXPECT_PLACE .. " / ตอนนี้ " .. game.PlaceId, Accent = placeOk and "Green" or "None", Icon = "shield-alert" })
local cardSpy = T.overview:Card({ Title = "Remote Spy", Value = "ปิด", Description = "บรรทัดใน buffer / remote ที่ดักอยู่", Accent = "None", Icon = "activity" })
local cardHook = T.overview:Card({ Title = "ดักขาออก (FireServer/InvokeServer)", Value = hookAvailable and (env.__TripleXCG_hooked and "พร้อม" or "hook ล้มเหลว") or "executor ไม่รองรับ", Description = "ต้องมี hookmetamethod + getnamecallmethod", Accent = (hookAvailable and env.__TripleXCG_hooked) and "Green" or "None", Icon = "zap" })
local cardDec = T.overview:Card({ Title = "Dump ซอร์ส (decompile)", Value = CAP.decompile and "พร้อม" or "ไม่มี decompile", Description = CAP.decompile and "ได้ซอร์สจาก decompile" or "จะได้แค่โครงโมดูล (key + ชื่อฟังก์ชัน + ค่าคงที่)", Accent = CAP.decompile and "Green" or "None", Icon = "code" })
local cardFile = T.overview:Card({ Title = "ไฟล์ล่าสุด", Value = "-", Description = "โฟลเดอร์ " .. FOLDER, Icon = "save" })

local secInfo = T.overview:Section({ Name = "สถานะรวม", Side = "Left", Icon = "briefcase" })
secInfo:Paragraph({
    Title = "ใช้งานได้ตอนนี้",
    Content = "Remote Spy / Dump ข้อมูลเกม / Dump ซอร์สสคริปต์ (v3) / ลดภาพเพิ่ม FPS / Anti-AFK / ต่อสู้ (Auto Block/Strike, Slip, Clinch, Takedown, Drive, GetUp, Stance, Taunt ยังไม่ทดสอบในเกม) / Replay Macro",
})
secInfo:Paragraph({
    Title = "ยังทำไม่ได้",
    Content = "กอด/Takedown, HP/Stamina, ฝึก/Career, แมตช์/บอท/Rank, ร้าน/Pass/โค้ด: ดูแท็บในหมวด \"ยังทำไม่ได้\" แต่ละการ์ดบอกว่าขาดข้อมูลอะไร ตัวที่ไม่มีซอร์สหรือตัวอย่าง args ใช้แท็บ Replay / Macro ยิงซ้ำการเรียกจริงที่ทำมือ 1 ครั้งได้",
})
secInfo:Paragraph({
    Title = "ความสามารถ executor ที่ตรวจเจอ",
    Content = ("decompile=%s  getscriptbytecode=%s  getscripts=%s  getloadedmodules=%s\nconstants=%s  protos=%s  upvalues=%s  getgc=%s\nhookmetamethod=%s  getcallingscript=%s  getnilinstances=%s"):format(
        tostring(CAP.decompile), tostring(CAP.bytecode), tostring(CAP.getscripts), tostring(CAP.loaded),
        tostring(CAP.getconstants), tostring(CAP.getprotos), tostring(CAP.getupvalues), tostring(CAP.getgc),
        tostring(hookAvailable), tostring(typeof(getcallingscript) == "function"), tostring(typeof(getnilinstances) == "function")),
})
local secLive = T.overview:Section({ Name = "สถานะสด", Side = "Right", Icon = "navigation" })
local liveP = secLive:Paragraph({ Title = "ตอนนี้", Content = "..." })

-- ===== Remote Spy =====
local secSpy = T.spy:Section({ Name = "ควบคุม", Side = "Left", Icon = "activity" })
secSpy:Toggle({
    Id = "spy-on", Name = "เปิด Remote Spy", Description = "ดักทุก RemoteEvent / UnreliableRemoteEvent / RemoteFunction ในเกม (buffer ล่าสุด " .. SPY_MAX .. " บรรทัด)", Default = false,
    Callback = function(v)
        spy.on = v == true
        if spy.on then
            spyAttachInbound()
            if not hookAvailable then notify("Warning", "Spy", "จับได้เฉพาะขาเข้า (ไม่มี hookmetamethod)", 4) end
        end
    end,
})
secSpy:Toggle({ Id = "spy-in", Name = "ขาเข้า (server → client)", Default = true, Callback = function(v) spy.inbound = v == true end })
secSpy:Toggle({ Id = "spy-out", Name = "ขาออก (client → server)", Default = true, Callback = function(v) spy.outbound = v == true end })
secSpy:Toggle({ Id = "spy-quiet", Name = "ลดเสียงรบกวน ScreenPos (1 ครั้ง/วินาที)", Description = "ScreenPos ยิงทุก ~0.3 วิ ถ้าปิดจะเต็ม buffer เร็ว (จำนวนครั้งยังนับครบในแคตตาล็อก)", Default = true, Callback = function(v) spy.quiet = v == true end })
secSpy:Toggle({ Id = "spy-caller", Name = "แสดงสคริปต์ที่ยิง (@path)", Description = "ต้องมี getcallingscript ใช้ชี้ว่าสคริปต์ไหนควร decompile", Default = true, Callback = function(v) spy.showCaller = v == true end })
secSpy:Slider({ Id = "spy-rate", Name = "กันถี่ (วินาทีต่อ remote)", Description = "บันทึกซ้ำ remote เดิมไม่เกิน 1 ครั้งต่อช่วงนี้ 0 = บันทึกทุกครั้ง", Min = 0, Max = 1, Step = 0.05, Default = 0.2, Callback = function(v) spy.rate = tonumber(v) or 0.2 end })
secSpy:Input({ Id = "spy-include", Name = "เฉพาะชื่อ (คั่นด้วย ,)", Placeholder = "เช่น strike,block", Default = "", Callback = function(v) spy.include = parseList(v) end })
secSpy:Input({ Id = "spy-mute", Name = "ซ่อนชื่อ (คั่นด้วย ,)", Placeholder = "เช่น screenpos", Default = "", Callback = function(v) spy.mute = parseList(v) end })

local secSpyOut = T.spy:Section({ Name = "ผลลัพธ์", Side = "Right", Icon = "save" })
secSpyOut:Button({
    Name = "เซฟ log เป็นไฟล์", Icon = "save",
    Callback = function()
        if #spy.buf == 0 then return notify("Warning", "Spy", "ยังไม่มี log", 3) end
        local ok, msg = writeOut("Spy.txt", spyText())
        notify(ok and "Success" or "Error", "Spy", ok and ("เซฟแล้ว " .. msg) or msg, 4)
    end,
})
secSpyOut:Button({
    Name = "เซฟแคตตาล็อก remote (ทุกตัว + จำนวนครั้ง)", Icon = "save",
    Callback = function()
        local ok, text, n = pcall(spyCatalog)
        if not ok then return notify("Error", "Spy", tostring(text), 4) end
        local ok2, msg = writeOut("RemoteCatalog.txt", text)
        notify(ok2 and "Success" or "Error", "Spy", ok2 and ("เซฟแล้ว " .. msg .. " (" .. n .. " remote)") or msg, 4)
    end,
})
secSpyOut:Button({
    Name = "คัดลอก 40 บรรทัดล่าสุด", Icon = "rotate-ccw",
    Callback = function()
        if #spy.buf == 0 then return notify("Warning", "Spy", "ยังไม่มี log", 3) end
        local ok = copyText(spyText(40))
        notify(ok and "Success" or "Error", "Spy", ok and "คัดลอกแล้ว" or "executor ไม่รองรับคลิปบอร์ด", 3)
    end,
})
secSpyOut:Button({
    Name = "ล้าง buffer", Icon = "rotate-ccw",
    Callback = function()
        table.clear(spy.buf)
        table.clear(spy.last)
        table.clear(spy.suppressed)
        spy.total = 0
        notify("Info", "Spy", "ล้างแล้ว", 2)
    end,
})
secSpyOut:Toggle({ Id = "spy-autosave", Name = "เซฟไฟล์อัตโนมัติ (ทุก 10 วิ)", Description = "เขียนทับ Spy.txt ขณะ Spy เปิดอยู่", Default = false, Callback = function(v) spy.autosave = v == true end })
secSpyOut:Paragraph({
    Title = "ขอบเขตที่ดักได้ / ไม่ได้",
    Content = "ดักได้: FireServer, InvokeServer (พร้อมค่าที่ server ส่งกลับ), OnClientEvent ของ RemoteEvent และ UnreliableRemoteEvent ทุกตัวที่ทั้งเกม รวมที่เพิ่มทีหลัง\nยังไม่ดัก: OnClientInvoke (server เรียก RemoteFunction ฝั่งเรา), การเรียก FireServer แบบ remote.FireServer(remote, ...) ที่ไม่ผ่าน namecall, และ remote ที่ executor เองเป็นคนยิง",
})
secSpyOut:Paragraph({
    Title = "วิธีเก็บข้อมูลให้ครบ",
    Content = "เปิด Spy แล้วทำทีละอย่าง: ต่อย 1 หมัด, กันหมัด, โดนต่อย, กอด/Takedown, เริ่มซ้อมกับบอท, เข้าแมตช์, แลกโค้ด, สปิน Perk 1 ครั้ง จากนั้นเซฟ log + แคตตาล็อก แล้วส่งไฟล์มา",
})

-- ===== Dump ข้อมูลเกม =====
local dumpBusy = false
local function runDump(label, fn)
    if dumpBusy then return notify("Warning", "Dump", "กำลัง dump อยู่ รอให้เสร็จก่อน", 3) end
    dumpBusy = true
    notify("Info", "Dump", "เริ่ม " .. label .. "...", 2)
    task.spawn(function()
        local ok, a, b = pcall(fn)
        dumpBusy = false
        if not ok then return notify("Error", "Dump", tostring(a), 5) end
        notify(a and "Success" or "Error", "Dump", a and ("เสร็จ → " .. tostring(b)) or tostring(b), 6)
    end)
end

local secD1 = T.dump:Section({ Name = "โครงสร้างเกม", Side = "Left", Icon = "briefcase" })
secD1:Button({ Name = "Dump Remote ทั้งหมด (รายชื่อ + ValueObject)", Icon = "briefcase", Callback = function() runDump("Remotes", dumpRemotes) end })
secD1:Button({ Name = "Dump ข้อมูลผู้เล่น / GUI / Attributes", Icon = "briefcase", Callback = function() runDump("ผู้เล่น", dumpPlayer) end })
local wsDepth = 3
secD1:Slider({ Id = "dump-wsdepth", Name = "ความลึก Workspace", Min = 1, Max = 6, Step = 1, Default = 3, Callback = function(v) wsDepth = math.floor(tonumber(v) or 3) end })
secD1:Button({ Name = "Dump Workspace", Icon = "briefcase", Callback = function() runDump("Workspace", function() return dumpWorkspace(wsDepth) end) end })
secD1:Paragraph({
    Title = "เก็บตอนอยู่ในแมตช์",
    Content = "กด Dump ข้อมูลผู้เล่นตอนกำลังต่อสู้ จะเห็น Attribute ของ Character (HP/Stamina ถ้าเกมเก็บไว้ที่นั่น)",
})

local secD2 = T.dump:Section({ Name = "ค่าในโมดูล ReplicatedStorage.Combat", Side = "Right", Icon = "sparkles" })
local modOptions = moduleNames()
local modPick = modOptions[1]
local modDepth = 4
secD2:Button({ Name = "ดัชนีย่อทุกโมดูล (key + ชนิด)", Icon = "briefcase", Callback = function() runDump("ดัชนีโมดูล", dumpIndex) end })
secD2:Button({ Name = "Dump ชุด Config หลัก (ละเอียด)", Icon = "briefcase", Callback = function() runDump("Config หลัก", function() return dumpModules(PRESET, modDepth, "ชุด Config หลัก") end) end })
secD2:Dropdown({ Id = "dump-mod", Name = "เลือกโมดูล", Description = "ดึงรายชื่อจาก Combat ตอนโหลดสคริปต์", Options = modOptions, Default = modPick, Callback = function(c) modPick = c end })
secD2:Slider({ Id = "dump-moddepth", Name = "ความลึกตาราง", Min = 1, Max = 6, Step = 1, Default = 4, Callback = function(v) modDepth = math.floor(tonumber(v) or 4) end })
secD2:Button({ Name = "Dump โมดูลที่เลือก", Icon = "briefcase", Callback = function() runDump("โมดูล " .. tostring(modPick), function() return dumpModules({ modPick }, modDepth, "โมดูล " .. tostring(modPick)) end) end })
secD2:Button({
    Name = "คัดลอกไฟล์ล่าสุดที่ dump/เซฟ", Icon = "rotate-ccw",
    Callback = function()
        if lastText == "" then return notify("Warning", "คัดลอก", "ยังไม่มีไฟล์", 3) end
        local ok = copyText(lastText)
        notify(ok and "Success" or "Error", "คัดลอก", ok and (lastFile .. " (" .. #lastText .. " ตัวอักษร)") or "executor ไม่รองรับคลิปบอร์ด", 4)
    end,
})
secD2:Paragraph({
    Title = "หมายเหตุ",
    Content = "Dump แบบนี้ require โมดูลแล้วอ่านค่า ถ้าโมดูลไหน require ล้มเหลวจะบันทึก error แทน ค่า function ขึ้นเป็น <function> (ไม่เห็นโค้ด) ถ้าต้องการโค้ดให้ใช้แท็บ Dump ซอร์สสคริปต์",
})

-- ===== Dump ซอร์สสคริปต์ =====
local srcScope = SRC_SCOPES[3]
local secS1 = T.src:Section({ Name = "Dump ทีละขอบเขต", Side = "Left", Icon = "code" })
secS1:Dropdown({ Id = "src-scope", Name = "ขอบเขตสคริปต์", Description = "PlayerScripts คือที่ที่ FighterController / TouchControls อยู่ (ยังไม่เคยได้ซอร์สจากไฟล์ที่ส่งมา ReplicatedStorage ได้ครบแล้ว)", Options = SRC_SCOPES, Default = srcScope, Callback = function(c) srcScope = c end })
secS1:Input({ Id = "src-filter", Name = "กรองชื่อสคริปต์ (คั่นด้วย ,)", Description = "ว่าง = ทั้งขอบเขต (ขอบเขตแบบคีย์เวิร์ดใช้ชุดคีย์เวิร์ดมาตรฐานของสคริปต์นี้)", Placeholder = "เช่น fighter,touch", Default = "", Callback = function(v) srcOpt.filter = parseList(v) end })
secS1:Toggle({ Id = "src-split", Name = "แยกไฟล์ละสคริปต์", Description = "เปิด: ไฟล์ละตัวใน TripleX_CombatGame/Source ปิด: รวมแล้วตัดเป็นก้อนละ ~900KB (กันเขียนไฟล์ใหญ่ไม่สำเร็จ)", Default = false, Callback = function(v) srcOpt.split = v == true end })
secS1:Toggle({ Id = "src-skipmesh", Name = "ข้าม FighterRig.MeshData", Description = "โมดูลข้อมูลโพลิกอนล้วน ๆ ไม่มีลอจิก (เป็นตัวทำให้ไฟล์ ReplicatedStorage ใหญ่ ~15MB)", Default = true, Callback = function(v) srcOpt.skipMesh = v == true end })
secS1:Toggle({ Id = "src-struct", Name = "ถ้า decompile ไม่ได้ ให้ดึงโครงโมดูลแทน", Description = "ใช้ require แล้วไล่ key / ชื่อฟังก์ชัน / ค่าคงที่ (เฉพาะ ModuleScript)", Default = true, Callback = function(v) srcOpt.structFallback = v == true end })
secS1:Toggle({ Id = "src-bytecode", Name = "ถ้าไม่ได้ซอร์ส ให้เซฟ bytecode (.luac)", Description = "ไว้ถอดนอกเกมด้วยเครื่องมือภายนอก ใช้ได้เมื่อ executor มี getscriptbytecode (ไฟล์อยู่ใน Source/bytecode)", Default = true, Callback = function(v) srcOpt.bytecode = v == true end })
secS1:Toggle({ Id = "src-gc", Name = "ใช้ getgc ดึงโครงฟังก์ชันของ LocalScript", Description = "หนักบนมือถือ เปิดเฉพาะเมื่อ decompile ใช้ไม่ได้และต้องการโครงของ LocalScript", Default = false, Callback = function(v) srcOpt.useGc = v == true end })
secS1:Slider({ Id = "src-timeout", Name = "หมดเวลาต่อสคริปต์ (วินาที)", Min = 3, Max = 30, Step = 1, Default = 12, Callback = function(v) srcOpt.timeout = tonumber(v) or 12 end })
secS1:Button({ Name = "เริ่ม Dump ขอบเขตที่เลือก", Icon = "code", Callback = function() local sc = srcScope runDump("ซอร์ส: " .. sc, function() return dumpSource(sc) end) end })
secS1:Button({ Name = "หยุด Dump", Icon = "rotate-ccw", Callback = function() srcOpt.running = false notify("Info", "Dump", "สั่งหยุดแล้ว จะหยุดหลังสคริปต์ปัจจุบัน", 3) end })
secS1:Paragraph({
    Title = "ข้อจำกัด",
    Content = "Script ที่รันฝั่ง server (เช่น Workspace.CageDamage) client อ่านซอร์สไม่ได้ ซอร์สที่ได้เป็นผล decompile ของ executor ชื่อตัวแปรอาจเพี้ยน ถ้า decompile ใช้ไม่ได้จะเหลือโครง/ bytecode ดูสรุปจำนวนใน SourceIndex_*.txt และรายการที่ไม่ได้ซอร์สท้ายไฟล์",
})

local secS2 = T.src:Section({ Name = "สคริปต์เดี่ยว / สถานะ", Side = "Right", Icon = "briefcase" })
local onePath = ""
secS2:Input({ Id = "src-onepath", Name = "เส้นทางสคริปต์", Placeholder = "PlayerScripts.FighterController", Default = "", Callback = function(v) onePath = tostring(v or "") end })
secS2:Button({ Name = "Dump สคริปต์นี้", Icon = "code", Callback = function() local p = onePath runDump("สคริปต์ " .. p, function() return dumpOneScript(p) end) end })
local srcProg = secS2:Paragraph({ Title = "ความคืบหน้า", Content = "ยังไม่เริ่ม" })
secS2:Button({
    Name = "คัดลอกไฟล์ล่าสุด", Icon = "rotate-ccw",
    Callback = function()
        if lastText == "" then return notify("Warning", "คัดลอก", "ยังไม่มีไฟล์", 3) end
        local ok = copyText(lastText)
        notify(ok and "Success" or "Error", "คัดลอก", ok and (lastFile .. " (" .. #lastText .. " ตัวอักษร)") or "executor ไม่รองรับคลิปบอร์ด", 4)
    end,
})

-- ===== ภาพ & FPS =====
local secFx = T.visual:Section({ Name = "เพิ่ม FPS (ฝั่งเรา)", Side = "Left", Icon = "activity" })
secFx:Toggle({
    Id = "fx-particles", Name = "ปิดพาร์ติเคิล/ไฟ/Trail/Beam ใน Workspace", Description = "สแกนซ้ำทุก 3 วิ ปิดแล้วคืนค่าที่เราปิดไว้", Default = false,
    Callback = function(v)
        fx.on = v == true
        if fx.on then task.spawn(fxSweep) else task.spawn(fxRestore) end
    end,
})
secFx:Toggle({
    Id = "fx-post", Name = "ปิด Blur/Bloom/SunRays/DOF + เงาโลก", Description = "คืนค่าเดิมเมื่อปิดสวิตช์", Default = false,
    Callback = function(v)
        fx.post = v == true
        postApply(fx.post)
    end,
})
local secUtil = T.visual:Section({ Name = "ทั่วไป", Side = "Right", Icon = "navigation" })
secUtil:Toggle({ Id = "anti-afk", Name = "Anti-AFK", Description = "กันโดนเตะเมื่อไม่ขยับ", Default = false, Callback = function(v) afk.on = v == true end })

----------------------------------------------------------------
-- 5) ต่อสู้อัตโนมัติ (v5): เลือกท่า / กัน / เดินเข้า ตามระยะ
--  ที่มาของทุกค่า (ตามได้):
--   [Spy.txt 2026-11-26]  args ของ Move / Strike / Block (เหมือน v4) และเป้า Workspace.CareerTraining.Partner
--   [ซอร์ส ReplicatedStorage]  CombatConfig.Moves (Arm/Leg/Path/Range/Reach/StepIn/Coil/Windup/Active/Recover/Stamina),
--        CombatConfig.stepReach, CombatConfig.Keys (ปุ่มดีฟอลต์), CombatConfig.LockOnRange = 18, CombatConfig.HitReach = 2.7
--        สูตรระยะจาก Combat.FighterAnim / Combat.Strikes.armLengths:
--          แขน: ระยะ = (ต้นแขน + ปลายแขน) * (Range + Reach) วัดจาก UpperTorso (เมื่อ Coil > 0.3) หรือไหล่
--          ขา : ระยะ = (Thigh + Shin) * 0.9 (Round) | 0.45 (Knee) | 1.05 (Wheel) | 0.95 (อื่น ๆ) วัดจากสะโพก
--          ก้าวเข้า (lunge) = StepIn * stepReach
--   [สคริปต์ 2K ของผู้ใช้]  โฟลเดอร์เป้า, การกดปุ่ม keypress / virtualinput / mouse1click, เดินเข้าหาด้วย Humanoid:Move, หมุนกล้อง, UI Prism
--  ยังไม่เคยรันในเกม: ตัวเลข uncalibrated ทุกตัวติดป้ายไว้ที่สไลเดอร์
----------------------------------------------------------------
-- ตัวแปรที่ส่วนอื่นของไฟล์ใช้ (5b / ลูปหลัก / unload) ประกาศไว้นอกบล็อก ส่วนที่เหลือเป็น local ในบล็อก do (กันชนขีดจำกัด 200 local ของฟังก์ชัน)
local COMBAT, cb, CR, validVec, myRoot, fightState, pullToward, candidateModels, fireBlock, ensureCombat, combatShutdown, cardCombat, cardHits
do
COMBAT = {
    remotesPath = { "Combat", "Remotes" },
    deadStates = { Down = true, KO = true },
    -- AIFighters / BoutBots: v4 · CareerTraining: Spy.txt (Workspace.CareerTraining.Partner) · ComparisonDummies: สคริปต์ 2K
    botFolders = { "AIFighters", "BoutBots", "CareerTraining", "ComparisonDummies" },
    parts = { "Head", "UpperTorso", "LowerTorso" },
}

local STYLE_AUTO, STYLE_ARMS, STYLE_LEGS = "อัตโนมัติตามระยะ", "ต่อย (แขน) เท่านั้น", "เตะ/เข่า เท่านั้น"
local MODE_AUTO, MODE_INPUT, MODE_REMOTE = "อัตโนมัติ (กดปุ่มจริงก่อน)", "กดปุ่มจริง", "ส่ง Remote"
local DEF_SMART, DEF_BLOCK, DEF_SLIP = "อัจฉริยะ (หลบ/กัน ตามท่า)", "กันอย่างเดียว", "หลบก่อน กันสำรอง"
local MOVE_AUTO = "อัตโนมัติ (ลองทีละวิธีจนเดินได้)"

cb = {
    blockOn = false, strikeOn = false,
    hold = 0.35,           -- ใช้เมื่ออ่าน Windup/Active ของท่าที่โจมตีมาไม่ได้ (v4: log เห็นกดค้าง 0.25-0.65)
    speed = 17.7, quality = 0.79, -- มัธยฐานจาก Spy เก่า uncalibrated ใช้เฉพาะโหมด Remote
    partName = "Head",
    players = true, bots = true,
    blocking = false, blockUntil = 0, busy = false,
    status = "ปิด", sent = { move = 0, strike = 0, block = 0, input = 0 },
    hit = { total = 0, a3true = 0, a3false = 0 },
    wired = false,
    -- ตั้งค่า Auto Fight (uncalibrated ทั้งหมด)
    mode = "auto", style = STYLE_AUTO,
    lungeShare = 0.7,      -- ออกท่าเมื่อขาดระยะไม่เกินสัดส่วนนี้ของ "ก้าวเข้า" (StepIn) ของท่านั้น
    closeFrac = 0.55,      -- ถือว่า "ประชิด" เมื่อระยะ <= สัดส่วนนี้ของระยะแขน (เลือก อัปเปอร์คัต/ฮุก/เข่า)
    chase = 40,            -- รัศมีหาเป้า (v5 ใช้ 18 = LockOnRange ทำให้เป้าที่ยืนไกลไม่ถูกเดินเข้าหา)
    blockGap = 3,          -- กันเมื่อท่าที่เล็งมา "ถึงตัวเรา" หรือขาดไม่เกินค่านี้ (stud)
    interval = 0.15, delayAdj = 0,
    approach = true, face = true, saveStamina = true, autoFightMode = true, autoLock = false, hud = true,
    -- v6: เตะ / ป้องกัน / เค้าเตอร์ / จับล็อก / สตามินา / การเดิน
    kickShare = 0.4,       -- โอกาสเลือกเตะเมื่อทั้งหมัดและเตะถึง
    highKick = 0.4,        -- สัดส่วนเตะสูง (ไม่กดตัวปรับ = เตะหัว)
    bodyKick = 0.25,       -- สัดส่วนเตะลำตัว (กด BodyShot ค้าง) ที่เหลือ = เตะต่ำ (กด KickLegs ค้าง)
    bodyPunch = 0.2,       -- โอกาสต่อยลำตัว (กด BodyShot ค้าง)
    catchOn = true,        -- จับขาเตะ (กด Grab ตอนเตะลำตัว/ต่ำมาถึง) ทดลอง
    sigOn = true,          -- ใช้ท่า Signature (ปุ่ม R) เมื่อเกจ Signature เต็ม
    checkLow = true,       -- เตะต่ำมา → กันต่ำ (เช็คเตะ) ทดลอง: Block arg2 = low
    readGuard = true,      -- อ่านการ์ดเป้า (Blocking/BlockLow/GuardBroken) + ส่วนที่บาดเจ็บสุด แล้วเลือกจุดตี
    pushSpeed = 10,        -- วิธีเดิน push: ความเร็วดันตัว (stud/s)
    -- v9: แตะก้านคอ / คอมโบ
    snapOn = true,         -- ศัตรูออกหมัด (การ์ดเปิด) → เตะก้านคอสวนทันที
    snapFirst = 0.35,      -- โอกาสสวนตั้งแต่หมัดแรก
    snapCombo = 0.85,      -- โอกาสสวนหมัดที่สองของคอมโบ (1-2)
    counterKick = 0.6,     -- เค้าเตอร์หลังหลบ/กันหมัด ใช้เตะก้านคอ
    comboRate = 0.45,      -- โอกาสเปิดคอมโบเมื่อบุกเอง
    -- v10
    learnOn = true,        -- เรียนว่าท่า/คอมโบไหนเข้า + ท่าต่อไปของศัตรู บันทึกลง AI_Learn.json
    bodyPlan = true,       -- ช่วงแรกเน้นลำตัว (ดูด StaminaMax ของเป้า) แล้วเปลี่ยนไปหาหัว
    bodyUntil = 0.55,      -- เปลี่ยนไปหาหัวเมื่อ StaminaMax ของเป้า ≤ สัดส่วนนี้ของ 100
    defMode = DEF_SMART,
    slipLead = 0.08,       -- หลบก่อนท่าถึงกี่วินาที
    slipMinWindup = 0.1,   -- ถ้าเหลือเวลาน้อยกว่านี้ ไม่ทันหลบ → กันแทน
    counterOn = true, beatOn = true,
    grabOn = true, grabEvery = 3.5, shoveOn = true, groundOn = false,
    restOn = true, restBelow = 0.22, restUntil = 0.5,
    stamLock = false,
    moveMethod = "auto",
    api = {},              -- ฟังก์ชันจากบล็อก 5b: slip / grab / shove / heldBy / ground / grabRange
}
CR = {}
local AF = {
    data = nil, dataErr = nil, seen = {}, nextAt = 0, readyAt = 0, last = nil, report = "-", moveDir = nil, moveGoal = nil,
    fmSent = false, lastLock = 0, rows = {},
    threat = nil, counter = nil, counterBias = nil, learn = {}, pending = {}, out = nil, missStreak = 0, landed = 0,
    resting = false, clinching = false, catching = false, sig = nil, sigAt = 0, lastCatch = 0, lastGrab = 0, lastShove = 0, lastGround = 0, mods = nil, catalog = nil, lastDef = "-",
}
-- ฟังก์ชันใหม่ของ v6 เก็บในตาราง X (กันชนขีดจำกัด local ของฟังก์ชัน)
local X = {}
local RunService = game:GetService("RunService")

-- ----- ตัวช่วยพื้นฐาน -----
local function resolveCombat()
    local f = ReplicatedStorage
    for _, seg in ipairs(COMBAT.remotesPath) do f = f and f:FindFirstChild(seg) end
    if not f then return false, "ไม่พบ ReplicatedStorage.Combat.Remotes" end
    for _, n in ipairs({ "Move", "Strike", "Block", "HitFx" }) do
        local r = f:FindFirstChild(n)
        if not (r and r:IsA("RemoteEvent")) then return false, "ไม่พบ RemoteEvent " .. n end
        CR[n] = r
    end
    CR.FightMode = f:FindFirstChild("FightMode")
    return true
end

function validVec(v)
    return typeof(v) == "Vector3" and v.X == v.X and v.Y == v.Y and v.Z == v.Z and v.Magnitude < 1e5
end

function myRoot()
    local ch = player.Character
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    if r and r:IsA("BasePart") and validVec(r.Position) then return r, ch end
    return nil, ch
end

function fightState(model)
    local ok, s = pcall(function() return model:GetAttribute("FightState") end)
    return ok and s or nil
end

-- ฟังก์ชันคณิตล้วน (เช็คได้โดยไม่ต้องเปิดเกม): จุดบนเป้าที่ขยับเข้าหาตัวเราไม่เกิน dist stud
function pullToward(from, to, dist)
    local d = to - from
    if d.Magnitude < 1e-3 then return from end
    return from + d.Unit * math.min(dist, d.Magnitude)
end

-- ----- ข้อมูลเกม (อ่านตอนรัน ไม่ฮาร์ดโค้ด) -----
local function loadGameData()
    if AF.data then return AF.data end
    local f = ReplicatedStorage:FindFirstChild("Combat")
    local m = f and f:FindFirstChild("CombatConfig")
    if not (m and m:IsA("ModuleScript")) then AF.dataErr = "ไม่พบ ReplicatedStorage.Combat.CombatConfig" return nil, AF.dataErr end
    local ok, C = pcall(require, m)
    if not ok or type(C) ~= "table" then AF.dataErr = "require CombatConfig ไม่สำเร็จ: " .. tostring(C) return nil, AF.dataErr end
    if type(C.Moves) ~= "table" then AF.dataErr = "CombatConfig.Moves ไม่ใช่ตาราง" return nil, AF.dataErr end
    AF.data, AF.dataErr = C, nil
    return C
end

-- ----- เรขาคณิตระยะท่า (สูตรจาก Combat.FighterAnim / Combat.Strikes.armLengths) -----
local function motor(model, name)
    -- ข้อต่อของเกมนี้เป็น AnimationConstraint (Combat.PhysicsBody.joints ไล่ GetDescendants เก็บตามชื่อ) ไม่ใช่ Motor6D
    local m = model:FindFirstChild(name, true)
    if m and (m:IsA("AnimationConstraint") or m:IsA("Motor6D")) then return m end
    return nil
end

local function armLengths(model, arm)
    local sh, el, wr = motor(model, arm .. "Shoulder"), motor(model, arm .. "Elbow"), motor(model, arm .. "Wrist")
    if not (sh and el and wr) then return nil end
    local upper = (sh.C1.Position - el.C0.Position).Magnitude
    local fore = (el.C1.Position - wr.C0.Position).Magnitude + wr.C1.Position.Magnitude
    return upper, fore
end

-- คืน (จุดเริ่มวัด, ระยะถึง stud, ข้อมูลท่า, ประมาณจากขนาดชิ้นส่วนไหม) หรือ nil, เหตุผล
-- ลำดับ: อ่านข้อต่อจริงตามสูตรเกม -> ถ้าไม่เจอข้อต่อ ประมาณจากขนาดชิ้นส่วนแขน/ขา (ติดป้าย ~ ใน HUD)
local function moveGeometry(C, model, name)
    local function partOf(m, n)
        local p = m:FindFirstChild(n, true)
        if p and p:IsA("BasePart") then return p end
        return nil
    end
    local M = C.Moves[name]
    if type(M) ~= "table" then return nil, "ไม่มีท่า " .. tostring(name) .. " ใน CombatConfig.Moves" end
    if M.Arm then
        local a, b = armLengths(model, M.Arm)
        local ut = partOf(model, "UpperTorso")
        local sh = motor(model, M.Arm .. "Shoulder")
        if a and ut and sh then
            local origin = (ut.CFrame * sh.C0).Position
            if (M.Coil or 0) > 0.3 then origin = ut.Position end
            return origin, (a + b) * ((M.Range or 0.95) + (M.Reach or 0)), M, false
        end
        -- สำรอง: ความยาวแขนจากขนาดชิ้นส่วน R15 (ต้นแขน + ปลายแขน + ครึ่งมือ)
        local ua, la, hd = partOf(model, M.Arm .. "UpperArm"), partOf(model, M.Arm .. "LowerArm"), partOf(model, M.Arm .. "Hand")
        if ut and ua and la then
            local len = ua.Size.Y + la.Size.Y + (hd and hd.Size.Y * 0.5 or 0)
            return ut.Position, len * ((M.Range or 0.95) + (M.Reach or 0)), M, true
        end
        local hrp = model:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then -- ค่าเดาสุดท้าย (ไม่ใช่ข้อมูลเกม) ให้ระบบยังขยับได้ ติดป้าย ~
            return hrp.Position, 2.4 * ((M.Range or 0.95) + (M.Reach or 0)), M, true
        end
        local miss = {}
        if not ut then miss[#miss + 1] = "UpperTorso" end
        if not ua then miss[#miss + 1] = M.Arm .. "UpperArm" end
        if not la then miss[#miss + 1] = M.Arm .. "LowerArm" end
        if not sh then miss[#miss + 1] = M.Arm .. "Shoulder(joint)" end
        return nil, "ไม่พบ: " .. table.concat(miss, ", ")
    elseif M.Leg then
        local lt = partOf(model, "LowerTorso")
        local hip = motor(model, M.Leg .. "Hip")
        local k
        if M.Path == "Round" then k = 0.9 elseif M.Path == "Knee" then k = 0.45 elseif M.Path == "Wheel" then k = 1.05 else k = 0.95 end
        local th, sn = model:GetAttribute("Thigh"), model:GetAttribute("Shin")
        if lt and hip then
            return (lt.CFrame * hip.C0).Position, ((th or 1) + (sn or 1)) * k, M, false -- fallback 1+1 เป็นของเกมเอง
        end
        local ul, ll = partOf(model, M.Leg .. "UpperLeg"), partOf(model, M.Leg .. "LowerLeg")
        if lt and ((th and sn) or (ul and ll)) then
            local len = (th and sn) and (th + sn) or (ul.Size.Y + ll.Size.Y)
            return lt.Position, len * k, M, true
        end
        local hrp2 = model:FindFirstChild("HumanoidRootPart")
        if hrp2 and hrp2:IsA("BasePart") then
            return hrp2.Position, 3.0 * k, M, true
        end
        return nil, "ไม่พบ: " .. (lt and "" or "LowerTorso ") .. (ul and "" or M.Leg .. "UpperLeg ") .. (ll and "" or M.Leg .. "LowerLeg")
    end
    return nil, "ท่า " .. tostring(name) .. " ไม่ใช่ท่าแขน/ขา"
end

local function stepCapOf(C, model, M)
    local sr = 1
    if type(C.stepReach) == "function" then
        local ok, v = pcall(C.stepReach, model, M.Arm ~= nil)
        if ok and type(v) == "number" and v == v then sr = v end
    end
    return (M.StepIn or 1.6) * sr
end

-- ----- รู้จักทุกท่าในเกม: อ่านจาก CombatConfig.Moves ทั้งหมด แล้วจัดประเภทเอง -----
-- ประเภท: straight (หมัดตรง) / hook (ฮุก/สวิง) / uppercut / kick / knee / grab / unknown
-- (v7: ตาม AI_Knowledge.txt จริง — Path / Grab / Punch / Elbow / Zone ของแต่ละท่า)
function X.kind(M, name)
    local ln = tostring(name or ""):lower()
    local t = type(M) == "table" and M or {}
    local p = t.Path
    if t.Grab or p == "Grab" or ln:find("clinch") or ln:find("shot") or ln:find("takedown") or ln:find("double") then return "grab" end
    if p == "Knee" or p == "FlyKnee" or ln:find("knee") then return "knee" end
    if t.Punch or t.Elbow then return p == "Spin" and "spin" or "overhand" end -- Spinning backfist/elbow, Superman punch
    if t.Leg then
        if p == "Front" or p == "BackKick" or t.Zone == "Body" then return "teep" end -- ถีบ/เตะหลัง เข้าลำตัว
        return "kick"
    end
    if p == "Uppercut" or ln:find("upper") then return "uppercut" end
    if p == "Swing" or ln:find("swing") or ln:find("hook") then return "hook" end
    if p == "Overhand" or ln:find("overhand") then return "overhand" end
    if t.Arm then return "straight" end
    if ln:find("knee") then return "knee" end
    if ln:find("kick") or ln:find("round") or ln:find("wheel") then return "kick" end
    if ln:find("jab") or ln:find("cross") or ln:find("punch") then return "straight" end
    return "unknown"
end

function X.catalog(C)
    if AF.catalog and AF.catalogOf == C then return AF.catalog end
    local list = {}
    for name, M in pairs(C.Moves) do
        if type(name) == "string" and type(M) == "table" and (M.Arm or M.Leg) and X.kind(M, name) ~= "grab"
            and not name:lower():find("ground") then -- ท่าบนพื้นไม่ใช้ตอนยืน (ClinchOnly/CatchOnly/Signature กรองตอนเลือกท่า)
            list[#list + 1] = name
        end
    end
    table.sort(list)
    AF.catalog, AF.catalogOf = list, C
    return list
end

function X.stateAllows(M, name)
    if M.ClinchOnly then return AF.clinching end
    if M.CatchOnly then return AF.catching end
    if M.Signature then return cb.sigOn and AF.sig == name and X.sigReady() end
    if AF.catching then return false end
    return true
end

-- Attribute "Signature" ของตัวละครเป็นเกจ 0..1 (ใน dump: 0.36) → ใช้ได้เมื่อเต็ม
function X.sigReady()
    local ch = player.Character
    local v = ch and ch:GetAttribute("Signature")
    return type(v) == "number" and v >= 0.99
end

-- หาท่า Signature ที่ติดตั้ง: ไล่ Attribute ของผู้เล่น/ตัวละคร หาค่าที่ตรงกับชื่อท่า Signature=true
function X.signature(C, me)
    local now = os.clock()
    if now - AF.sigAt < 5 then return AF.sig end
    AF.sigAt, AF.sig = now, nil
    local function scan(inst)
        if typeof(inst) ~= "Instance" then return end
        local ok, a = pcall(function() return inst:GetAttributes() end)
        if not ok then return end
        for _, v in pairs(a) do
            if type(v) == "string" and type(C.Moves[v]) == "table" and C.Moves[v].Signature then AF.sig = v return end
        end
    end
    scan(player)
    if not AF.sig then scan(me) end
    return AF.sig
end

function X.styleAllows(kind)
    if cb.style == STYLE_ARMS then return kind == "straight" or kind == "hook" or kind == "uppercut" or kind == "overhand" end
    if cb.style == STYLE_LEGS then return kind == "kick" or kind == "teep" or kind == "knee" end
    return true
end

-- จังหวะของท่า (จาก CombatConfig หรือที่เรียนรู้จากการโดนจริง ถ้าเป็นท่าที่ config ไม่มี)
function X.timing(C, name)
    local M = C and type(C.Moves) == "table" and C.Moves[name] or nil
    if type(M) == "table" then return M.Windup or 0.2, M.Active or 0.2, M.Recover or 0.3, M end
    local L = AF.learn[tostring(name)]
    if L and L.hitN > 0 then return math.max(0.05, L.hitSum / L.hitN - 0.05), 0.15, 0.35, nil end
    return 0.25, 0.2, 0.35, nil
end

function X.isLowPart(p)
    local n = typeof(p) == "Instance" and p.Name or ""
    return n:find("Leg") ~= nil or n:find("Foot") ~= nil or n == "LowerTorso"
end

function X.ping()
    local ok, p = pcall(function() return player:GetNetworkPing() end)
    if ok and type(p) == "number" and p == p then return math.clamp(p, 0, 0.3) end
    return 0.06
end

function X.stamFrac(model)
    if typeof(model) ~= "Instance" then return nil end
    local s = model:GetAttribute("Stamina")
    local mx = model:GetAttribute("StaminaMax") or model:GetAttribute("MaxStamina") or (AF.data and AF.data.MaxStamina)
    if type(s) ~= "number" then return nil end
    if type(mx) ~= "number" or mx <= 0 then mx = 100 end
    return math.clamp(s / mx, 0, 1)
end

-- ขาข้างที่ใกล้เราที่สุดของเป้า (ใช้เล็งเตะต่ำ)
function X.legPart(tgt, from)
    local best, bd
    local fp = typeof(from) == "Instance" and from.Position or from
    for _, n in ipairs({ "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }) do
        local p = tgt:FindFirstChild(n)
        if p and p:IsA("BasePart") and validVec(p.Position) then
            local d = fp and (p.Position - fp).Magnitude or 0
            if not bd or d < bd then best, bd = p, d end
        end
    end
    return best
end

-- ----- เป้าหมาย -----
local function isAlive(model)
    local st = fightState(model)
    if st and COMBAT.deadStates[st] then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return true
end

function candidateModels()
    local list, me = {}, player.Character
    local dup = {}
    local function add(m)
        if typeof(m) == "Instance" and m:IsA("Model") and m ~= me and not dup[m] and m.Parent then
            dup[m] = true
            list[#list + 1] = m
        end
    end
    if cb.players then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then add(p.Character) end
        end
    end
    if cb.bots then
        for _, fname in ipairs(COMBAT.botFolders) do
            local f = workspace:FindFirstChild(fname)
            if f then
                for _, m in ipairs(f:GetChildren()) do add(m) end
            end
        end
        -- นักสู้ที่เคยเป็นผู้โจมตีใน Move ขาเข้า (ข้อมูลจริงจาก remote ไม่ต้องรู้ชื่อโฟลเดอร์)
        for m, t in pairs(AF.seen) do
            if m.Parent and os.clock() - t < 120 then add(m) else AF.seen[m] = nil end
        end
    end
    return list
end

local function nearestTarget(root, maxDist)
    local best, bd
    for _, m in ipairs(candidateModels()) do
        local r = m:FindFirstChild("HumanoidRootPart")
        if r and r:IsA("BasePart") and validVec(r.Position) and isAlive(m) then
            local d = (r.Position - root.Position).Magnitude
            if d <= maxDist and (not bd or d < bd) then best, bd = m, d end
        end
    end
    return best, bd
end

-- ----- ส่ง Block (รูปแบบจาก Spy.txt: Block(bool, false, เวลา server, nil)) -----
-- arg2 = กันต่ำ (เดาจาก Attribute BlockLow + ทิปเกม "บล็อก ต่ำ ตอนเตะถึงเพื่อเช็ค") ยังไม่ยืนยัน
function fireBlock(down, low)
    if not CR.Block then return end
    low = down and low == true or false
    local ok = pcall(function() CR.Block:FireServer(down, low, workspace:GetServerTimeNow(), nil) end)
    if ok then
        cb.sent.block += 1
        cb.blocking = down
        cb.blockingLow = low
    end
end

-- ----- ป้องกันอัจฉริยะ: เลือก หลบ (Slip ทิศที่เหมาะกับท่า) หรือ กัน ตามเวลาที่เหลือ + สตามินา -----
-- จาก config: Slip.Stamina = 4.5 / Slip.Time = 0.55 แต่ตอนกัน StaminaRegenBlocking = 0.35 → หลบคุ้มกว่ากันเกือบทุกกรณี
X.SLIP_FOR = {
    straight = { "Left", "Right" }, -- หมัดตรง: หลบข้าง
    overhand = { "Left", "Right" }, -- โอเวอร์แฮนด์/ซูเปอร์แมน: หลบข้าง
    spin = { "Duck" },              -- หมุนแบ็คฟิสต์/ศอก: ก้ม
    teep = { "Left", "Right" },     -- ถีบ/เตะเข้าลำตัว: หลบข้าง
    kick_body = { "Left", "Right" },
    hook = { "Duck" },              -- ฮุก/สวิง: ก้มหลบ
    uppercut = { "Back" },          -- อัปเปอร์คัต: ถอย
    kick_high = { "Duck" },         -- เตะสูง: ก้ม
    kick_low = { "Back" },          -- เตะต่ำ: ถอยขา
    knee = { "Back" },
    grab = { "Back" },              -- โดนเข้าจับ/ช็อต: ถอยหนี
}

function X.blockFor(t, name, kind, low)
    if not cb.blocking or (cb.blockingLow or false) ~= (low == true) then fireBlock(true, low) end
    cb.blockUntil = math.max(cb.blockUntil, os.clock() + t)
    AF.lastDef, AF.counterBias = "กัน " .. tostring(name), "Block"
    cb.status = ("กัน %s [%s] (%.2fs)"):format(tostring(name), tostring(kind), t)
end

function X.defend(me, kind, windup, active, name)
    local left = windup - X.ping()
    local sf = X.stamFrac(me)
    -- เตะต่ำ: เช็คด้วยการกันต่ำตอนขาถึง (วิธีที่เกมแนะนำ)
    if kind == "kick_low" and cb.checkLow then
        X.blockFor(math.max(0, left) + active + 0.05, name, "เช็คเตะต่ำ", true)
        return
    end
    local dirs = X.SLIP_FOR[kind]
    local wantSlip = cb.defMode ~= DEF_BLOCK and dirs ~= nil and cb.api.slip ~= nil
        and left >= cb.slipMinWindup
    -- โหมดอัจฉริยะ: หมัดตรงตอนสตามินาน้อย กันถูกกว่าหลบ / เตะกับเข่าหลบเสมอถ้าทัน (กันเตะเสียสตามินาเยอะ)
    -- สตามินาไม่พอหลบ (4.5) → กัน
    local stam = me:GetAttribute("Stamina")
    if type(stam) == "number" and stam < 5 and not cb.stamLock then wantSlip = false end
    if not wantSlip then
        X.blockFor(math.max(0, left) + active + 0.05, name, kind) -- ปล่อยการ์ดเร็วสุด (กันอยู่ regen เหลือ 35%)
        return
    end
    local dir = dirs[math.random(1, #dirs)]
    AF.lastDef = "หลบ " .. dir .. " ← " .. tostring(name)
    task.delay(math.max(0, left - cb.slipLead), function()
        if not alive then return end
        local ok, err = cb.api.slip(dir)
        if ok then
            AF.counterBias = dir
            cb.status = ("หลบ %s ← %s [%s]"):format(dir, tostring(name), kind)
        else
            X.blockFor(active + 0.12, name, kind)
            cb.status = ("หลบไม่ได้ (%s) → กัน %s"):format(tostring(err), tostring(name))
        end
    end)
end

-- ท่าที่ผู้อื่นเล็งมาที่ตัวเรา: สแกนว่าเป็นท่าอะไร ถึงไหม เหลือเวลาเท่าไร แล้ว หลบ/กัน + ตั้งจังหวะเค้าเตอร์
local function onIncomingMove(attacker, moveName, aimPos, part)
    if typeof(attacker) == "Instance" and attacker:IsA("Model") then AF.seen[attacker] = os.clock() end
    if not alive then return end
    if typeof(attacker) ~= "Instance" or not attacker:IsA("Model") then return end
    local _, me = myRoot()
    if me and attacker == me then -- Move ของเราเอง: จำว่า Signature ที่ติดตั้งคือท่าไหน
        local Cm = loadGameData()
        local Mm = Cm and Cm.Moves[moveName]
        if type(Mm) == "table" and Mm.Signature then AF.sig = moveName end
        return
    end
    if not me then return end
    if typeof(part) ~= "Instance" or not part:IsDescendantOf(me) then return end
    local now = os.clock()
    local C = loadGameData()
    local windup, active, recover, M = X.timing(C, moveName)
    local kind = X.kind(M, moveName)
    if kind == "kick" then
        kind = part.Name == "UpperTorso" and "kick_body" or X.isLowPart(part) and "kick_low" or "kick_high"
    end
    local key = tostring(moveName)
    local L = AF.learn[key]
    if not L then L = { n = 0, hitN = 0, hitSum = 0, kind = kind, known = M ~= nil } AF.learn[key] = L end
    L.n += 1
    AF.pending[#AF.pending + 1] = { name = key, attacker = attacker, t = now }
    if #AF.pending > 12 then table.remove(AF.pending, 1) end
    AF.threat = { attacker = attacker, name = key, kind = kind, t = now, hitAt = now + windup, endAt = now + windup + active }
    -- เค้าเตอร์: ช่วงที่ศัตรูกำลังดึงท่ากลับ (Recover) คือช่องโหว่
    if cb.counterOn then
        AF.counter = { tgt = attacker, kind = kind, from = now + windup + active * 0.6, to = now + windup + active + recover + 0.2 }
    end
    -- ศัตรูออกหมัด = การ์ดเปิด → เตะก้านคอสวน (หมัดที่สองของ 1-2 สวนแทบทุกครั้ง เพราะเขาทุ่มตัวมาแล้ว)
    local punch = kind == "straight" or kind == "hook" or kind == "overhand" or kind == "uppercut"
    -- ทายท่าต่อไป: จำลำดับท่าที่คนนี้ชอบต่อกัน (เช่น Jab → Cross)
    local opp = attacker.Name
    local le = AF.lastEnemy
    if le and le.attacker == attacker and now - le.t < 1.2 then X.recordTrans(opp, le.name, key) end
    AF.lastEnemy = { attacker = attacker, name = key, t = now }
    local pn, pp = X.predict(opp, key)
    AF.pred = pn and { name = pn, p = pp, t = now, kind = X.kind(C and C.Moves[pn], pn) } or nil
    local pk = AF.pred and pp >= 0.45 and AF.pred.kind or nil
    local predPunch = pk == "straight" or pk == "hook" or pk == "overhand" or pk == "uppercut"
    if punch then
        local lp = AF.lastPunch
        -- หมัดที่ 2 จริง หรือ AI ทายว่าหมัดถัดไปกำลังจะมา → สวนก้านคอแบบหมัดที่ 2
        local second = (lp ~= nil and lp.attacker == attacker and now - lp.t < 0.75) or predPunch
        AF.lastPunch = { attacker = attacker, t = now }
        if cb.snapOn and cb.strikeOn and math.random() < (second and cb.snapCombo or cb.snapFirst)
            and X.snapKick and X.snapKick(attacker, (second and "สวนหมัดที่ 2 " or "สวน ") .. key, second) then
            return
        end
    end
    if not cb.blockOn then return end
    local st = fightState(me)
    if st and COMBAT.deadStates[st] then return end

    local threat, why = true, "ไม่ทราบระยะผู้โจมตี"
    if M and C then
        local o, reach = moveGeometry(C, attacker, moveName)
        if o and part:IsA("BasePart") then
            local gap = (part.Position - o).Magnitude - reach
            local cap = stepCapOf(C, attacker, M)
            threat = gap <= cap + cb.blockGap
            why = ("%s ขาด %.1f (ก้าว %.1f)"):format(key, gap, cap)
        end
    end
    if not threat then cb.status = "ไม่กัน (ตีไม่ถึง → รอสวน): " .. why return end
    if cb.busy then cb.status = "โดน " .. key .. " ระหว่างออกท่า" return end -- ตัวเกมปล่อยการ์ดตอนเราออกท่า
    -- จับขาเตะ (Grapple.CatchWindow 0.75 / CatchReach): เตะเตะกลาง/ต่ำ/ถีบ ที่ไม่ใช่ Signature → กันแล้วกด Grab ตอนขาถึง
    if cb.catchOn and M and not M.Signature and (kind == "kick_body" or kind == "kick_low" or kind == "teep") and not X.bodyHurt(me)
        and os.clock() - AF.lastCatch > 1.5 and X.tryCatch(C, windup, active, key) then return end
    X.defend(me, kind, windup, active, key)
end

local function onHitFx(...)
    local a = table.pack(...)
    local _, me = myRoot()
    if me and a[4] == me and type(a[3]) == "boolean" then
        cb.hit.total += 1
        if a[3] then cb.hit.a3true += 1 else cb.hit.a3false += 1 end
    end
    if not me then return end
    local now, models = os.clock(), {}
    for i = 1, a.n do
        local v = a[i]
        if typeof(v) == "Instance" and v:IsA("Model") then models[v] = true end
    end
    -- ท่าของเราเข้าเป้า
    local out = AF.out
    if out and not out.done and models[out.tgt] and now - out.t < 1.2 then
        out.done = true
        AF.missStreak = 0
        AF.landed += 1
        X.shotHit(out)
        return
    end
    -- ท่าของศัตรูโดนเรา: เรียนรู้เวลาจริง Move → โดน (ใช้กับท่าที่ CombatConfig ไม่มีข้อมูล)
    if models[me] then
        for i = #AF.pending, 1, -1 do
            local p = AF.pending[i]
            if models[p.attacker] and now - p.t < 1.5 then
                local L = AF.learn[p.name]
                if L then L.hitN += 1 L.hitSum += now - p.t end
                table.remove(AF.pending, i)
                break
            end
        end
    end
end

function ensureCombat()
    local ok, err = resolveCombat()
    if not ok then return false, err end
    if not cb.wired then
        cb.wired = true
        track(CR.Move.OnClientEvent:Connect(function(...) pcall(onIncomingMove, ...) end))
        track(CR.HitFx.OnClientEvent:Connect(function(...) pcall(onHitFx, ...) end))
    end
    return true
end

-- ----- กดปุ่มจริง (วิธีเดียวกับสคริปต์ 2K: keypress / virtualinput / mouse1click) -----
local function envFn(name)
    local f
    pcall(function() f = env[name] end)
    if type(f) ~= "function" then pcall(function() f = _G[name] end) end
    return type(f) == "function" and f or nil
end
local IN = {
    keypress = envFn("keypress"), keyrelease = envFn("keyrelease"), virtualinput = envFn("virtualinput"),
    m1click = envFn("mouse1click"), m2click = envFn("mouse2click"),
    m1press = envFn("mouse1press"), m1release = envFn("mouse1release"),
    m2press = envFn("mouse2press"), m2release = envFn("mouse2release"),
}
pcall(function() X.VIM = game:GetService("VirtualInputManager") end)

-- ช่องทางของเกมเอง: PlayerScripts.TouchInput.hold/let ฉีด input ปลอมเข้า FighterController.began ตรงๆ
-- (ดูจาก dump: began เช็ค CombatConfig.DefaultKeys[ท่า] เทียบ KeyCode/UserInputType ของ input) ไม่ต้องพึ่ง keypress
function IN.touch()
    if IN.ti ~= nil then return IN.ti or nil end
    local ps = player:FindFirstChild("PlayerScripts")
    local m = ps and ps:FindFirstChild("TouchInput")
    local ok, r = false, nil
    if m then ok, r = pcall(require, m) end
    IN.ti = (ok and type(r) == "table" and type(r.hold) == "function" and type(r.let) == "function") and r or false
    return IN.ti or nil
end

function IN.tap(code)
    local t = IN.touch()
    if not t then return false end
    local ok = pcall(t.hold, code, "txauto")
    task.delay(0.07, function() pcall(t.let, code, "txauto") end)
    return ok
end

local function canInput(spec)
    if not spec then return false end
    if IN.touch() then return true end
    if spec.m == 1 then return IN.m1click ~= nil or (IN.m1press ~= nil and IN.m1release ~= nil) end
    if spec.m == 2 then return IN.m2click ~= nil or (IN.m2press ~= nil and IN.m2release ~= nil) end
    if spec.k then return IN.keypress ~= nil or IN.virtualinput ~= nil end
    return false
end

local function pressKeyCode(code)
    if IN.keypress then
        pcall(IN.keypress, code)
        if IN.keyrelease then task.delay(0.05, function() pcall(IN.keyrelease, code) end) end
        return true
    end
    if IN.virtualinput then
        pcall(IN.virtualinput, "KeyCode", code, 1)
        task.delay(0.05, function() pcall(IN.virtualinput, "KeyCode", code, 0) end)
        return true
    end
    return false
end

local function pressMouse(btn)
    if btn == 1 then
        if IN.m1click then pcall(IN.m1click) return true end
        if IN.m1press and IN.m1release then pcall(IN.m1press) task.delay(0.05, function() pcall(IN.m1release) end) return true end
    else
        if IN.m2click then pcall(IN.m2click) return true end
        if IN.m2press and IN.m2release then pcall(IN.m2press) task.delay(0.05, function() pcall(IN.m2release) end) return true end
    end
    return false
end

local function doInput(spec)
    if cb.inputVia ~= "exec" then
        local code = spec.m == 1 and Enum.UserInputType.MouseButton1 or spec.m == 2 and Enum.UserInputType.MouseButton2 or spec.k
        if code and IN.tap(code) then return true end
    end
    if spec.m then return pressMouse(spec.m) end
    return pressKeyCode(spec.k)
end

-- กดค้าง/ปล่อย (ใช้กับปุ่มตัวปรับ เช่น สูง/ต่ำ)
function X.holdSpec(spec, down)
    local code = spec.m == 1 and Enum.UserInputType.MouseButton1 or spec.m == 2 and Enum.UserInputType.MouseButton2 or spec.k
    local t = IN.touch()
    if t and code then return pcall(down and t.hold or t.let, code, "txmod") end
    if spec.k and X.VIM then
        return pcall(function() X.VIM:SendKeyEvent(down, spec.k, false, game) end)
    end
    if spec.k and IN.virtualinput then return pcall(IN.virtualinput, "KeyCode", spec.k, down and 1 or 0) end
    return false
end

-- ปุ่มของท่าจาก CombatConfig.Keys (ปุ่มดีฟอลต์ของเกม ถ้าผู้เล่นตั้งปุ่มใหม่ในเกม ต้องแก้ให้ตรงเอง)
local function inputSpecFor(C, action)
    local list = type(C.Keys) == "table" and C.Keys[action]
    if type(list) ~= "table" then return nil end
    for _, k in ipairs(list) do
        if k == Enum.UserInputType.MouseButton1 then return { m = 1 } end
        if k == Enum.UserInputType.MouseButton2 then return { m = 2 } end
        if typeof(k) == "EnumItem" and k.EnumType == Enum.KeyCode then
            local n = k.Name
            if not (n:find("^Button") or n:find("^DPad") or n:find("^Thumbstick")) then return { k = k } end
        end
    end
    return nil
end

-- ปุ่มตัวปรับระดับ สูง/ต่ำ (จอเกมมีปุ่ม "สูง" "ต่ำ") หาเองจาก CombatConfig.Keys ด้วยชื่อ action ที่ไม่ใช่ท่า
function X.modSpec(C, which)
    if AF.mods == nil and type(C.Keys) == "table" and (C.Keys.KickLegs or C.Keys.BodyShot) then
        AF.mods = { low = C.Keys.KickLegs and "KickLegs" or nil, body = C.Keys.BodyShot and "BodyShot" or nil }
    end
    if AF.mods == nil then
        AF.mods = {}
        if type(C.Keys) == "table" then
            for action in pairs(C.Keys) do
                local a = tostring(action):lower()
                if not C.Moves[action] then
                    if (a:find("low") or a:find("body") or a:find("level")) and not AF.mods.low then AF.mods.low = action end
                    if (a:find("high") or a:find("head")) and not AF.mods.high then AF.mods.high = action end
                end
            end
        end
    end
    local action = AF.mods[which]
    if not action then return nil end
    return inputSpecFor(C, action), action
end

-- จับขาเตะ: ยกการ์ด แล้วกดปุ่ม Grab ของเกมตอนขาถึง (ถ้าจับได้ Combat.Grapple.holding จะเป็น kind "Kick" → Sweep/Single)
function X.tryCatch(C, windup, active, name)
    local spec = inputSpecFor(C, "Grab")
    if not (spec and canInput(spec)) then return false end
    AF.lastCatch = os.clock()
    X.blockFor(math.max(0, windup - X.ping()) + active + 0.05, name, "จับขา")
    task.delay(math.max(0, windup - X.ping() - 0.02), function()
        if not alive then return end
        if cb.blocking then fireBlock(false) end
        doInput(spec)
        cb.status = "จับขา " .. tostring(name) .. " (กด Grab)"
    end)
    AF.lastDef = "จับขา " .. tostring(name)
    return true
end

local function faceTo(pos, pitch)
    local cam = workspace.CurrentCamera
    if not cam then return end
    local p = cam.CFrame.Position
    pcall(function() cam.CFrame = CFrame.lookAt(p, pitch and pos or Vector3.new(pos.X, p.Y, pos.Z)) end)
end

-- ----- การเดิน (v5 ใช้ Humanoid:Move บน Heartbeat อย่างเดียว ในวิดีโอไม่เดิน) -----
-- v6: มี 4 วิธี และสลับวิธีอัตโนมัติถ้าตัวไม่ขยับเข้าใกล้ภายใน 0.6 วินาที
--   control  = แทรกเวกเตอร์เข้า ControlModule ของ PlayerModule (moveFunction + GetMoveVector) เหมือนดันจอยเอง
--   humanoid = Humanoid:Move ทุกเฟรม (หลัง ControlModule ด้วย BindToRenderStep)
--   moveto   = Humanoid:MoveTo จุดเป้า
--   key      = กด W/S ค้าง (keypress / VirtualInputManager / TouchInput) โดยหันกล้องเข้าเป้า
local MV = { order = { "stick", "stick2", "key", "push", "humanoid", "moveto", "control" }, idx = 1, cur = "stick", lastPos = nil, lastT = 0,
    works = nil, fails = 0, key = nil, ctrl = nil, patched = false, lastMoveTo = 0 }

function X.controls()
    if MV.ctrl ~= nil then return MV.ctrl or nil end
    local ps = player:FindFirstChild("PlayerScripts")
    local pm = ps and ps:FindFirstChild("PlayerModule")
    local c
    if pm then pcall(function() c = require(pm):GetControls() end) end
    MV.ctrl = c or false
    return c
end

-- เวกเตอร์โลก → เวกเตอร์อิงกล้องแบบที่ GetMoveVector คืน (หน้า = -Z)
function X.camRelative(dir)
    local cam = workspace.CurrentCamera
    if not cam then return dir end
    local lv = cam.CFrame.LookVector
    local flat = Vector3.new(lv.X, 0, lv.Z)
    if flat.Magnitude < 1e-3 then return dir end
    local v = CFrame.lookAt(Vector3.zero, flat.Unit):VectorToObjectSpace(dir)
    return Vector3.new(v.X, 0, v.Z)
end

function X.moveActive()
    return AF.moveDir ~= nil and alive and cb.strikeOn
end

function X.patchControls()
    if MV.patched then return end
    local c = X.controls()
    if not c then return end
    MV.patched = true
    local origMF = rawget(c, "moveFunction") or c.moveFunction
    if type(origMF) == "function" then
        MV.origMF = origMF
        c.moveFunction = function(plr, vec, rel, ...)
            if MV.cur == "control" and X.moveActive() then return origMF(plr, AF.moveDir, false, ...) end
            return origMF(plr, vec, rel, ...)
        end
    end
    local origGMV = c.GetMoveVector
    if type(origGMV) == "function" then
        MV.origGMV, MV.hadOwnGMV = origGMV, rawget(c, "GetMoveVector") ~= nil
        c.GetMoveVector = function(self, ...)
            if MV.cur == "control" and X.moveActive() then return X.camRelative(AF.moveDir) end
            return origGMV(self, ...)
        end
    end
end

function X.unpatchControls()
    local c = MV.ctrl
    if not (MV.patched and c) then return end
    if MV.origMF then c.moveFunction = MV.origMF end
    if MV.origGMV then
        if MV.hadOwnGMV then c.GetMoveVector = MV.origGMV else c.GetMoveVector = nil end
    end
    MV.patched = false
end

-- กดค้างปุ่มเดิน (code = Enum.KeyCode.W/S หรือ nil = ปล่อย)
function X.key(code)
    if MV.key == code then return end
    -- v7: เกมไม่มี ControlModule เดินด้วยปุ่มของตัวเอง (CombatConfig.Keys MoveUp=W MoveDown=S) จึงฉีดผ่าน TouchInput ก่อน
    local function send(c, down)
        local t = IN.touch()
        if t and pcall(down and t.hold or t.let, c, "txmove") then return end
        if X.VIM then
            local ok = pcall(function() X.VIM:SendKeyEvent(down, c, false, game) end)
            if ok then return end
        end
        if IN.keypress and IN.keyrelease then
            local vk = c == Enum.KeyCode.W and 0x57 or c == Enum.KeyCode.S and 0x53 or c == Enum.KeyCode.A and 0x41 or 0x44
            pcall(down and IN.keypress or IN.keyrelease, vk)
        end
    end
    if MV.key then send(MV.key, false) end
    MV.key = code
    if code then send(code, true) end
end

function X.setMove(dir, goal, back)
    AF.moveDir, AF.moveGoal, AF.moveBack = dir, goal, back == true
    if not dir then
        MV.lastPos = nil
        X.key(nil)
    end
end

-- จอยของเกมเอง: แทน TouchInput.stick ให้คืนทิศของเรา (ชนิดค่าที่คืนเรียนจากค่าจริงตอนไม่ได้เดิน)
-- stick = แกน y เดินหน้าเป็นบวก · stick2 = แกน y เดินหน้าเป็นลบ (แบบพิกัดจอ)
function X.patchStick()
    if MV.stickPatched then return end
    local t = IN.touch()
    if not (t and type(t.stick) == "function") then return end
    MV.stickPatched = true
    local orig = t.stick
    MV.origStick = orig
    t.stick = function(...)
        if (MV.cur == "stick" or MV.cur == "stick2") and X.moveActive() then
            local v = X.camRelative(AF.moveDir) -- หน้า = -Z
            local fwd = MV.cur == "stick" and -v.Z or v.Z
            if MV.stickType == "Vector3" then return Vector3.new(v.X, 0, v.Z) end
            return Vector2.new(v.X, fwd)
        end
        local r = table.pack(orig(...))
        if r.n > 0 and r[1] ~= nil then MV.stickType = typeof(r[1]) end
        return table.unpack(r, 1, r.n)
    end
end

function X.unpatchStick()
    local t = IN.ti
    if MV.stickPatched and t and MV.origStick then t.stick = MV.origStick end
    MV.stickPatched = false
end

function X.applyMove()
    X.patchStick()
    if not X.moveActive() then
        if MV.key then X.key(nil) end
        return
    end
    local d = AF.moveDir
    local ch = player.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local m = MV.cur
    if m == "control" then
        X.patchControls()
        if not MV.patched and hum then pcall(function() hum:Move(d, false) end) end
    elseif m == "humanoid" then
        if hum then pcall(function() hum:Move(d, false) end) end
    elseif m == "push" then
        -- ดันตัวด้วยความเร็วฟิสิกส์ (ตัวละครเราเป็น network owner) ใช้เมื่อปุ่ม/จอยของเกมไม่ตอบ
        local r = myRoot()
        if r then
            pcall(function()
                local v = r.AssemblyLinearVelocity
                r.AssemblyLinearVelocity = Vector3.new(d.X * cb.pushSpeed, v.Y, d.Z * cb.pushSpeed)
            end)
        end
    elseif m == "moveto" then
        local now = os.clock()
        if hum and AF.moveGoal and now - MV.lastMoveTo > 0.2 then
            MV.lastMoveTo = now
            pcall(function() hum:MoveTo(AF.moveGoal) end)
        end
    end
    if m == "key" then X.key(AF.moveBack and Enum.KeyCode.S or Enum.KeyCode.W) elseif MV.key then X.key(nil) end
end

-- ตรวจว่าเดินได้จริงไหม ถ้าไม่ขยับตามทิศ สลับไปวิธีถัดไป
function X.moveCheck(root)
    if cb.moveMethod ~= "auto" then MV.cur = cb.moveMethod return end
    if not AF.moveDir then MV.lastPos = nil return end
    local now = os.clock()
    if not MV.lastPos then MV.lastPos, MV.lastT = root.Position, now return end
    if now - MV.lastT < 0.6 then return end
    local moved = (root.Position - MV.lastPos) * Vector3.new(1, 0, 1)
    if moved:Dot(AF.moveDir) < 0.5 then
        -- วิธีที่เคยเดินได้แล้ว ต้องไม่ขยับ 3 รอบติดก่อนสลับ (กันสลับตอนแค่ชนตัวคู่ต่อสู้)
        MV.miss = (MV.miss or 0) + 1
        if MV.works ~= MV.cur or MV.miss >= 3 then
            MV.fails += 1
            MV.miss = 0
            MV.idx = MV.idx % #MV.order + 1
            MV.cur = MV.order[MV.idx]
            if MV.cur == "control" and not X.controls() then MV.idx = 1 MV.cur = MV.order[1] end -- เกมนี้ไม่มี ControlModule
            if (MV.cur == "stick" or MV.cur == "stick2") and not MV.stickPatched then MV.idx = MV.idx % #MV.order + 1 MV.cur = MV.order[MV.idx] end
            X.key(nil)
        end
    else
        MV.works, MV.miss = MV.cur, 0
    end
    MV.lastPos, MV.lastT = root.Position, now
end

pcall(function() RunService:BindToRenderStep("TXAutoMove", Enum.RenderPriority.Input.Value + 10, function() pcall(X.applyMove) end) end)
track(RunService.Heartbeat:Connect(function()
    pcall(X.applyMove)
    -- ล็อกสตามินาฝั่ง client (ทดลอง): server เป็นคนคุมค่าจริง
    if cb.stamLock and alive then
        local _, me = myRoot()
        if me then
            local mx = me:GetAttribute("StaminaMax") or me:GetAttribute("MaxStamina") or (AF.data and AF.data.MaxStamina)
            if type(mx) == "number" and me:GetAttribute("Stamina") ~= mx then pcall(function() me:SetAttribute("Stamina", mx) end) end
        end
    end
end))
cleanups[#cleanups + 1] = function()
    pcall(function() RunService:UnbindFromRenderStep("TXAutoMove") end)
    pcall(X.key, nil)
    pcall(X.unpatchControls)
    pcall(X.unpatchStick)
end

-- ----- เลือกท่า -----
-- ปุ่มของท่า: { spec, hold = วินาทีกดค้าง, back = กด S ค้างด้วย }
function X.specFor(C, name)
    local s = inputSpecFor(C, name)
    if s then return s end
    local M = C.Moves[name]
    if type(M) ~= "table" then return nil end
    if M.Signature then
        s = inputSpecFor(C, "Signature")
        return s and { m = s.m, k = s.k } or nil
    end
    for pn, P in pairs(C.Moves) do
        if type(P) == "table" and (P.Hold == name or P.HoldBack == name) then
            local ps = inputSpecFor(C, pn)
            if ps then return { m = ps.m, k = ps.k, hold = 0.4, back = P.HoldBack == name } end
        end
    end
    -- เข่าในคลินช์ / กวาดหลังจับขา: ใช้ปุ่มเตะข้างเดียวกัน (เดา ยังไม่ยืนยัน)
    if M.Leg and (M.ClinchOnly or M.CatchOnly) then
        local ps = inputSpecFor(C, M.Leg == "Left" and "LeadRound" or "RearRound")
        if ps then return { m = ps.m, k = ps.k } end
    end
    return nil
end

function X.press(spec)
    if not spec.hold then return doInput(spec) end
    local back = spec.back and { k = Enum.KeyCode.S } or nil
    if back then X.holdSpec(back, true) end
    local ok = X.holdSpec(spec, true)
    task.wait(spec.hold)
    X.holdSpec(spec, false)
    if back then X.holdSpec(back, false) end
    return ok
end

local function useModeFor(C, name)
    local spec = X.specFor(C, name)
    local inputOk = spec ~= nil and canInput(spec)
    if cb.mode == "remote" then return "remote", nil end
    if cb.mode == "input" then return inputOk and "input" or nil, spec end
    return inputOk and "input" or "remote", spec
end

-- เลือกจากแถวที่ใช้ได้: prefer = ชุดประเภทที่อยากได้ (ถ้ามี) · fast = เอา Windup สั้นสุด (ใช้เค้าเตอร์/ชิงตี)
function X.choose(rows, prefer, fast, sf)
    local pool = {}
    for _, r in ipairs(rows) do
        if r.ok and (not prefer or prefer[r.kind]) then pool[#pool + 1] = r end
    end
    if #pool == 0 and prefer then return X.choose(rows, nil, fast, sf) end
    if #pool == 0 then return nil end
    if fast then
        local best
        for _, r in ipairs(pool) do
            if not best or (r.M.Windup or 0.2) < (best.M.Windup or 0.2) then best = r end
        end
        return best
    end
    if #pool > 1 and AF.last then -- ไม่ซ้ำท่าเดิมถ้ามีทางเลือก
        local filtered = {}
        for _, r in ipairs(pool) do if r.name ~= AF.last then filtered[#filtered + 1] = r end end
        if #filtered > 0 then pool = filtered end
    end
    local total, ws = 0, {}
    for i, r in ipairs(pool) do
        local cost = math.max(r.M.Stamina or 10, 1)
        if r.M.FreeRepeats then cost = cost * 0.6 end -- Jab: FreeRepeats = 2
        local w = (r.M.Damage or r.M.KO or 0.5) / cost
        w = w * X.learnFactor(r.name, AF.curOpp) -- ท่าที่เข้าบ่อยกับคนนี้ได้น้ำหนักเพิ่ม
        if r.M.Signature then w = w * 1.5 end
        if sf and sf < 0.5 then w = w / cost end -- สตามินาน้อย: เน้นท่าประหยัด
        ws[i] = w
        total += w
    end
    local x = math.random() * total
    for i, r in ipairs(pool) do
        x -= ws[i]
        if x <= 0 then return r end
    end
    return pool[#pool]
end

-- ตารางระยะของทุกท่ากับเป้านี้ + ท่าที่เลือก (ฟังก์ชันนี้ไม่ส่งอะไรไปเซิร์ฟเวอร์)
local function planAttack(C, me, tgt, part)
    local rows = {}
    local stam = me:GetAttribute("Stamina")
    local sf = X.stamFrac(me)
    local leg = X.legPart(tgt, part)
    local dMin
    X.signature(C, me)
    local myHrp, tHrp = me:FindFirstChild("HumanoidRootPart"), tgt:FindFirstChild("HumanoidRootPart")
    for _, name in ipairs(X.catalog(C)) do
        local M0 = C.Moves[name]
        local kind = X.kind(M0, name)
        if X.styleAllows(kind) and X.stateAllows(M0, name) then
            local o, reach, M, est = moveGeometry(C, me, name)
            if M0.Signature and type(M0.Step) == "table" and type(M0.Step.Ideal) == "number" and myHrp and tHrp then
                -- Signature: ระยะในอุดมคติจาก Step.Ideal (วัดราก-ราก) ยอมคลาด ±1 / ไม่เกิน Step.Most
                local d = (tHrp.Position - myHrp.Position).Magnitude
                local how, spec = useModeFor(C, name)
                local hi = math.min(M0.Step.Ideal + 1, M0.Step.Most or (M0.Step.Ideal + 1))
                local row = { name = name, M = M0, est = true, reach = M0.Step.Ideal, cap = 1, d = d, gap = d - M0.Step.Ideal, how = how, spec = spec,
                    stamOk = cb.stamLock or not (cb.saveStamina and type(stam) == "number" and stam < (M0.Stamina or 0)), kind = kind, sig = true }
                row.ok = d >= M0.Step.Ideal - 1 and d <= hi and how == "input" and row.stamOk
                rows[#rows + 1] = row
            elseif o then
                local cap = stepCapOf(C, me, M)
                local aim = part
                if kind == "kick" and leg and (leg.Position - o).Magnitude < (part.Position - o).Magnitude then aim = leg end
                local d = (aim.Position - o).Magnitude
                local gap = d - reach
                local how, spec = useModeFor(C, name)
                local stamOk = cb.stamLock or not (cb.saveStamina and type(stam) == "number" and type(M.Stamina) == "number" and stam < M.Stamina)
                local row = { name = name, M = M, est = est, reach = reach, cap = cap, d = d, gap = gap, how = how, spec = spec, stamOk = stamOk,
                    kind = kind, arm = M.Arm ~= nil, knee = kind == "knee" }
                row.ok = gap <= cb.lungeShare * cap and how ~= nil and stamOk
                rows[#rows + 1] = row
                if row.arm and (not dMin or d < dMin) then dMin = d end
            else
                rows[#rows + 1] = { name = name, err = reach }
            end
        end
    end
    -- เกจ Signature เต็มแต่ยังไม่รู้ว่าติดท่าไหน → กด R ที่ระยะกลางของท่า Signature ทั้งหมด (~2.7)
    if cb.sigOn and not AF.sig and X.sigReady() and myHrp and tHrp and not AF.clinching and not AF.catching then
        local how, spec = useModeFor(C, "Signature")
        local d = (tHrp.Position - myHrp.Position).Magnitude
        local G = { Windup = 0.4, Active = 0.15, Recover = 0.45, Stamina = 18, Damage = 1.7, Signature = true }
        local row = { name = "Signature(R)", M = G, est = true, reach = 2.7, cap = 1, d = d, gap = d - 2.7, how = how, spec = spec,
            stamOk = cb.stamLock or not (type(stam) == "number" and stam < 18), kind = "kick", sig = true }
        row.ok = d >= 2 and d <= 3.6 and how == "input" and row.stamOk
        rows[#rows + 1] = row
    end
    -- ย่าน: ประชิด = อัปเปอร์คัต/ฮุก/เข่า · ระยะกลาง = สุ่มระหว่างหมัดกับเตะตาม kickShare · ไกล = ท่าที่ยาวสุด
    local shortest
    for _, r in ipairs(rows) do
        if r.reach and r.arm and (not shortest or r.reach < shortest) then shortest = r.reach end
    end
    local close = (dMin and shortest and dMin <= cb.closeFrac * shortest) or AF.clinching
    local has = { arm = false, kick = false, close = false }
    for _, r in ipairs(rows) do
        if r.ok then
            if r.arm then has.arm = true end
            if r.kind == "kick" or r.kind == "teep" or r.kind == "spin" then has.kick = true end
            if r.kind == "uppercut" or r.kind == "hook" or r.kind == "knee" then has.close = true end
        end
    end
    local prefer, band
    if close and has.close and not (has.kick and math.random() < cb.kickShare * 0.3) then
        prefer, band = { uppercut = true, hook = true, knee = true }, "ประชิด"
    elseif has.kick and (not has.arm or math.random() < cb.kickShare) then
        prefer, band = { kick = true, teep = true, spin = true }, "เตะ"
    elseif has.arm then
        prefer, band = { straight = true, hook = true, uppercut = true, overhand = true }, "กลาง (ท่าแขน)"
    elseif has.kick or has.close then
        prefer, band = nil, "ไกล (ขา)"
    else
        band = "ไกลเกิน"
    end
    local pick = band ~= "ไกลเกิน" and X.choose(rows, prefer, false, sf) or nil
    return pick, band, rows
end

local function rowsText(rows)
    local t = {}
    for _, r in ipairs(rows) do
        if r.err then
            t[#t + 1] = ("%-13s ?  (%s)"):format(r.name, tostring(r.err))
        else
            t[#t + 1] = ("%-13s %-8s ถึง %.1f%s | ห่าง %.1f | ขาด %+.1f | ก้าว %.1f | %s%s"):format(
                r.name, r.kind or "", r.reach, r.est and "~" or "", r.d, r.gap, r.cap, r.ok and "ตีได้" or "ยัง", r.how and ("/" .. r.how) or "/ไม่มีวิธีออกท่า")
        end
    end
    return table.concat(t, "\n")
end

-- ----- ออกท่า -----
local function attackRemote(M, tgt, part, root, C, name)
    local point = pullToward(part.Position, root.Position, 0.5)
    if cb.blocking then fireBlock(false) end
    local okM = pcall(function() CR.Move:FireServer(name, point, part, workspace:GetServerTimeNow()) end)
    if okM then cb.sent.move += 1 end
    -- หน่วง Move -> Strike ตามเวลาท่าใน CombatConfig (Windup + ครึ่ง Active) เทียบ Spy.txt เห็น 0.24-0.67 วินาที
    task.wait(math.max(0.05, (M.Windup or 0.2) + 0.5 * (M.Active or 0.2) + cb.delayAdj))
    local root2 = myRoot()
    if not (alive and cb.strikeOn and root2 and tgt.Parent and part.Parent) then return false, "ยกเลิกก่อน Strike (เป้าหลุด/ปิดสวิตช์)" end
    local _, me = myRoot()
    local o, reach = moveGeometry(C, me, name)
    if o then
        local gap = (part.Position - o).Magnitude - reach
        if gap > stepCapOf(C, me, M) then return false, ("ยกเลิกก่อน Strike: เป้าหลุดระยะ (ขาด %.1f)"):format(gap) end
    end
    local okS = pcall(function()
        local spd = cb.clampSpeed and cb.clampSpeed(cb.speed) or cb.speed
        CR.Strike:FireServer(name, tgt, part.Name, spd, point, cb.quality, workspace:GetServerTimeNow())
    end)
    if okS then cb.sent.strike += 1 end
    return true
end

local function attackInput(M, spec, part, pitch)
    if cb.face then faceTo(part.Position, pitch) end
    if cb.blocking then fireBlock(false) end
    local ok = doInput(spec)
    if ok then cb.sent.input += 1 end
    task.wait(0.06)
    if ok then return true end
    return false, "กดปุ่มไม่สำเร็จ"
end

-- ออกท่าที่เลือก: เตะจะสุ่ม สูง/ต่ำ (เล็งหัว หรือ ขาข้างใกล้) + กดปุ่ม สูง/ต่ำ ของเกมถ้าหาเจอ
-- สแกนเป้า: การ์ด (Blocking/BlockLow/GuardBroken) + ค่าพลังส่วนต่างๆ (Head/Body/LeftLeg/RightLeg เทียบ Cap)
function X.scanTarget(tgt)
    local function a(n) local v = tgt:GetAttribute(n) return v end
    local g = { blocking = a("Blocking") == true, low = a("BlockLow") == true, broken = a("GuardBroken") == true }
    local function frac(v, cap) if type(v) ~= "number" then return 1 end return v / ((type(cap) == "number" and cap > 0) and cap or 100) end
    g.head = frac(a("Head"), a("HeadCap"))
    g.body = frac(a("Body"), a("BodyCap"))
    g.legs = math.min(frac(a("LeftLeg"), a("LeftLegCap")), frac(a("RightLeg"), a("RightLegCap")))
    local r = a("Rocked")
    g.rocked = r == true or r == "Rocked" or (type(r) == "number" and r >= 0.35) -- dump: Rocked = 0.02 ตอนปกติ
    g.guardTxt = g.broken and "การ์ดแตก" or g.blocking and (g.low and "กันต่ำ" or "กันสูง") or "ไม่กัน"
    return g
end

-- แผนลำตัวก่อน: StaminaMax ของเป้ายังสูง → ตีลำตัวให้เพดานสตามินาลด / ต่ำแล้ว → หาหัว
function X.bodyPhase(tgt)
    local mx = tgt:GetAttribute("StaminaMax")
    local full = (AF.data and AF.data.MaxStamina) or 100
    if type(mx) ~= "number" then return "mixed" end
    return mx / full > cb.bodyUntil and "body" or "head"
end

function X.execute(C, pick, tgt, part, root)
    local aim, height = part, nil
    local g = cb.readGuard and X.scanTarget(tgt) or nil
    if pick.kind == "kick" and not pick.sig then
        -- เตะ Round: ไม่กดตัวปรับ = หัว · BodyShot ค้าง = ลำตัว · KickLegs ค้าง = ขา
        local ts = X.stamAbs(tgt)
        local wH, wB = cb.highKick, cb.bodyKick
        if pick.forceH then wH, wB = pick.forceH == "high" and 1 or 0, pick.forceH == "body" and 1 or 0 end
        local wL = math.max(0, 1 - wH - wB)
        if AF.missStreak >= 2 then wH = wH * 0.5 end -- ตีไม่เข้า → ลงล่างมากขึ้น
        if ts and ts < 0.3 then wH = wH + 0.25 end -- เป้าเหนื่อย → หาหัว
        if g then
            if g.broken or g.rocked then wH = wH + 1
            elseif g.blocking and g.low then wH, wL = wH + 0.6, wL * 0.2 -- กันต่ำ → เตะหัว
            elseif g.blocking then wH, wB, wL = wH * 0.15, wB + 0.3, wL + 0.4 end -- กันสูง → ลำตัว/ขา
            -- ส่วนที่บาดเจ็บสุดได้น้ำหนักเพิ่ม
            local lowest = math.min(g.head, g.body, g.legs)
            if lowest < 0.85 then
                if lowest == g.head then wH += 0.4 elseif lowest == g.body then wB += 0.4 else wL += 0.4 end
            end
        end
        if cb.bodyPlan and not pick.forceH then
            local ph = X.bodyPhase(tgt)
            if ph == "body" and not (g and (g.rocked or g.broken)) then wB, wH = wB + 0.6, wH * 0.5
            elseif ph == "head" then wH = wH + 0.6 end
        end
        if pick.forceH then wL = pick.forceH == "low" and 1 or 0 end
        local x = math.random() * (wH + wB + wL)
        height = pick.forceH or (x < wH and "high" or x < wH + wB and "body" or "low")
    elseif (pick.kind == "straight" or pick.kind == "hook" or pick.kind == "uppercut") and not AF.clinching then
        local pB = cb.bodyPunch
        if AF.missStreak >= 2 then pB = math.min(1, pB + 0.3) end
        if g then
            if g.broken or g.rocked or (g.blocking and g.low) then pB = 0
            elseif g.blocking then pB = math.max(pB, 0.7) end
            if g.body < g.head - 0.15 then pB = math.min(1, pB + 0.25) end
        end
        if cb.bodyPlan then
            local ph = X.bodyPhase(tgt)
            if ph == "body" and not (g and (g.rocked or g.broken or (g.blocking and g.low))) then pB = math.max(pB, 0.5)
            elseif ph == "head" then pB = math.min(pB, 0.15) end
        end
        if math.random() < pB then height = "body" end
        if pick.forceH then height = pick.forceH ~= "high" and pick.forceH or nil end
    end
    if height == "low" then
        aim = X.legPart(tgt, root) or tgt:FindFirstChild("LowerTorso") or part
    elseif height == "body" then
        aim = tgt:FindFirstChild("UpperTorso") or part
    elseif height == "high" then
        aim = tgt:FindFirstChild("Head") or part
    end
    if pick.how == "input" then
        local mod = height and X.modSpec(C, height) or nil
        if mod then X.holdSpec(mod, true) task.wait(0.03) end
        if cb.face then faceTo(aim.Position, height ~= nil and not mod) end
        if cb.blocking then fireBlock(false) end
        local ok = X.press(pick.spec)
        if ok then cb.sent.input += 1 end
        task.wait(0.06)
        if mod then task.delay(0.15, function() X.holdSpec(mod, false) end) end
        return ok, ok and nil or "กดปุ่มไม่สำเร็จ", height
    end
    local ok, why = attackRemote(pick.M, tgt, aim, root, C, pick.name)
    return ok, why, height
end

-- เตะที่ใช้ได้ตอนนี้: fast = เร็วสุด (LeadRound) ไม่งั้นแรงสุด (RearRound) ถ้าสตามินาพอ
function X.bestKick(rows, fast)
    local best
    for _, r in ipairs(rows) do
        if r.ok and r.kind == "kick" and not r.sig and r.how then
            if not best then best = r
            elseif fast and (r.M.Windup or 0.3) < (best.M.Windup or 0.3) then best = r
            elseif not fast and (r.M.KO or 0) * X.learnFactor(r.name, AF.curOpp) > (best.M.KO or 0) * X.learnFactor(best.name, AF.curOpp) then best = r end
        end
    end
    return best
end

-- เตะก้านคอสวนทันทีที่ศัตรูออกหมัด (เรียกจาก onIncomingMove ไม่รอรอบ fightStep)
function X.snapKick(attacker, why, fast)
    if cb.busy or not alive or os.clock() < AF.readyAt - 0.05 then return false end
    local C = loadGameData()
    local root, me = myRoot()
    if not (C and root and me) then return false end
    local part = attacker:FindFirstChild("Head") or attacker:FindFirstChild("HumanoidRootPart")
    if not (part and part:IsA("BasePart")) then return false end
    AF.curOpp = attacker.Name
    local _, _, rows = planAttack(C, me, attacker, part)
    local k = X.bestKick(rows, fast)
    if not k then return false end
    k.forceH = "high"
    cb.busy = true
    AF.combo, AF.counter = nil, nil
    if cb.blocking then fireBlock(false) end
    task.spawn(function()
        local ok, res = pcall(X.execute, C, k, attacker, part, root)
        cb.busy = false
        local M = k.M
        AF.readyAt = os.clock() + (M.Windup or 0.2) + (M.Active or 0.2) + (M.Recover or 0.3)
        AF.nextAt = AF.readyAt + cb.interval
        AF.last = k.name
        X.shot(attacker, k.name, nil)
        cb.status = (ok and res) and ("แตะก้านคอ %s ← %s"):format(k.name, why) or ("สวนไม่สำเร็จ: " .. tostring(res))
        AF.lastDef = "แตะก้านคอ ← " .. why
    end)
    return true
end

-- คอมโบ (h = บังคับระดับ: high = ก้านคอ/หัว, body = ลำตัว, low = ขา)
X.COMBOS = {
    { { n = "Jab" }, { n = "Cross" } },
    { { n = "Jab" }, { n = "Cross" }, { n = "LeftSwing" } },
    { { n = "Jab" }, { n = "Cross" }, { n = "LeadRound", h = "high" } },
    { { n = "Jab" }, { n = "RearRound", h = "high" } },
    { { n = "Cross" }, { n = "LeftSwing" }, { n = "RearRound", h = "high" } },
    { { n = "Jab", h = "body" }, { n = "LeadRound", h = "high" } },
    { { n = "Jab" }, { n = "Jab" }, { n = "Cross" } },
    { { n = "LeftSwing" }, { n = "RightUppercut" } },
    { { n = "RearRound", h = "low" }, { n = "Cross" }, { n = "LeadRound", h = "high" } },
    { { n = "Cross", h = "body" }, { n = "LeftSwing" }, { n = "RearRound", h = "high" } },
}

function X.rowByName(rows, n)
    for _, r in ipairs(rows) do if r.name == n then return r end end
    return nil
end

function X.startCombo(rows, me)
    local stam = me:GetAttribute("Stamina")
    local cand, ws, total = {}, {}, 0
    for _, c in ipairs(X.COMBOS) do
        local first = X.rowByName(rows, c[1].n)
        local okAll, cost, kicks = first ~= nil and first.ok, 0, 0
        for _, st in ipairs(c) do
            local r = X.rowByName(rows, st.n)
            if not (r and r.how) then okAll = false break end
            cost += r.M.Stamina or 15
            if r.kind == "kick" then kicks += 1 end
        end
        if okAll and (cb.stamLock or type(stam) ~= "number" or stam - cost >= 10) then
            local key = {}
            for _, st in ipairs(c) do key[#key + 1] = st.n .. (st.h and ("/" .. st.h) or "") end
            key = table.concat(key, " > ")
            local w = (kicks > 0 and (0.4 + cb.kickShare + cb.highKick) or 1) * X.comboFactor(key, #c)
            c.key = key
            cand[#cand + 1], ws[#ws + 1] = c, w
            total += w
        end
    end
    if #cand == 0 then return nil end
    local x, pickC = math.random() * total, cand[#cand]
    for i, c in ipairs(cand) do x -= ws[i] if x <= 0 then pickC = c break end end
    AF.combo = {}
    for i = 2, #pickC do AF.combo[#AF.combo + 1] = pickC[i] end
    if #AF.combo == 0 then AF.combo = nil end
    AF.comboUntil = os.clock() + 2.5
    AF.comboKey = pickC.key
    if cb.learnOn and pickC.key then
        local e = AF.mem.combos[pickC.key] or { n = 0, h = 0 }
        e.n += 1
        AF.mem.combos[pickC.key] = e
        AF.memDirty = true
    end
    local r = X.rowByName(rows, pickC[1].n)
    r.forceH = pickC[1].h
    return r
end

local function lockOnKey(C)
    local spec = inputSpecFor(C, "LockOn")
    if spec and canInput(spec) then return doInput(spec) end
    return false
end

local function fireFightMode()
    local ok0, err0 = ensureCombat()
    if not ok0 then return false, err0 end
    if not CR.FightMode then return false, "ไม่พบ RemoteEvent FightMode" end
    local _, me = myRoot()
    if not me then return false, "ไม่มีตัวละคร" end
    if fightState(me) == "Workout" or me:GetAttribute("InBout") == true
        or player:GetAttribute("MatchState") == "Tutorial" or me:GetAttribute("LeagueRef") == true then
        return false, "สถานะตอนนี้ไม่อนุญาตให้สลับ FightMode (Workout/InBout/Tutorial/League)"
    end
    CR.FightMode:FireServer(true) -- ส่งค่า bool ไม่ใช่การสลับ จึงไม่ปิดโหมดโดยไม่ตั้งใจ
    return true
end

-- ควรจับล็อกไหม: สวนเตะ / เป้ามึน / เป้าเหนื่อย / ตีไม่เข้าหลายครั้ง (การ์ดแน่น)
function X.grabReason(tgt, dist, ctr, counterNow)
    local range = cb.api.grabRange and cb.api.grabRange() or 6
    if dist > range then return nil end
    local g = X.scanTarget(tgt)
    local isRocked = g.rocked
    local ts = X.stamAbs(tgt)
    if AF.clinching then -- อยู่ในคลินช์: ทุ่มด้วย ClinchShot เมื่อเป้าอ่อนแรง
        if isRocked or (ts and ts < 0.45) then return "Takedown", "คลินช์ → ClinchShot" end
        return nil
    end
    if counterNow and ctr and (ctr.kind == "kick_high" or ctr.kind == "kick_low" or ctr.kind == "kick_body" or ctr.kind == "teep") then return "Shot", "สวนเตะ → Shot" end
    if isRocked then return "Shot", "เป้ามึน (Rocked)" end
    if ts and ts < 0.25 then return "Shot", ("เป้าสตามินาต่ำ %.0f%%"):format(ts * 100) end
    if AF.missStreak >= 3 then return "Clinch", "ตีไม่เข้า " .. AF.missStreak .. " ครั้ง (การ์ดแน่น)" end
    -- เป้ายืนกันค้าง → ช็อต (FightStyle Striker ช็อตเร็วขึ้น)
    if g.blocking then
        AF.blockSince = AF.blockSince or os.clock()
        local need = tgt:GetAttribute("FightStyle") == "Striker" and 0.6 or 1.0
        if os.clock() - AF.blockSince > need then AF.blockSince = nil return "Shot", "เป้ายืนกันค้าง (" .. g.guardTxt .. ")" end
    else
        AF.blockSince = nil
    end
    return nil
end

-- ทิศเค้าเตอร์ที่เหมาะกับวิธีที่เราหลบ/กัน
X.COUNTER_PREFER = {
    Duck = { uppercut = true, hook = true },
    Left = { hook = true, straight = true },
    Right = { hook = true, straight = true },
    Back = { kick = true, teep = true, straight = true },
    Block = { straight = true, hook = true },
}

-- ----- วงรอบหลัก 1 รอบ -----
local function fightStep()
    local C, cerr = loadGameData()
    if not C then cb.status = "อ่าน CombatConfig ไม่ได้ (ปิดการตัดสินใจ): " .. tostring(cerr) return end
    local root, me = myRoot()
    if not root then cb.status = "ไม่มีตัวละคร" X.setMove(nil) return end
    local st = fightState(me)
    if st and COMBAT.deadStates[st] then cb.status = "ตัวเรา " .. st X.setMove(nil) return end
    if cb.busy then return end
    local now = os.clock()
    X.moveCheck(root)

    -- โดนจับอยู่ → ผลักหนี
    if cb.shoveOn and cb.api.heldBy and cb.api.shove and cb.api.heldBy(me) then
        X.setMove(nil)
        if now - AF.lastShove > 0.4 then
            AF.lastShove = now
            local ok, e = cb.api.shove()
            cb.status = ok and "โดนจับ → Shove" or ("โดนจับ: " .. tostring(e))
        end
        return
    end
    -- สถานะจับ: เราจับใครอยู่ไหม (kind "Kick" = จับขาเตะได้)
    AF.clinching, AF.catching = false, false
    if cb.api.holding then
        local held, hk = cb.api.holding(me)
        if held then
            if hk == "Kick" then AF.catching = true else AF.clinching = true end
        end
    end
    if AF.catching and cb.api.single and now - AF.lastGrab > 0.4 and math.random() < 0.5 then
        AF.lastGrab = now
        local ok = cb.api.single()
        if ok then cb.status = "จับขาได้ → Single leg" return end
    end
    -- เป้าล้ม/OpenGuard → ลงพื้นตาม
    if cb.groundOn and cb.api.ground and now - AF.lastGround > 1 then
        AF.lastGround = now
        if cb.api.ground() then cb.status = "ลงพื้นตามเป้า" X.setMove(nil) return end
    end

    local chase = cb.chase or C.LockOnRange or 18
    local tgt, rootDist = nearestTarget(root, chase)
    if not tgt then
        X.setMove(nil)
        cb.status = ("ไม่มีเป้าในรัศมี %.0f stud (โฟลเดอร์ที่หา: %s + ผู้เล่น)"):format(chase, table.concat(COMBAT.botFolders, "/"))
        AF.report = cb.status
        return
    end
    AF.curOpp = tgt.Name
    local part = tgt:FindFirstChild(cb.partName) or tgt:FindFirstChild("HumanoidRootPart")
    if not (part and part:IsA("BasePart") and validVec(part.Position)) then cb.status = "ไม่พบ " .. cb.partName .. " บนเป้า" X.setMove(nil) return end

    if cb.autoFightMode and not AF.fmSent then
        AF.fmSent = true
        local ok, e = fireFightMode()
        if not ok then cb.status = "FightMode: " .. tostring(e) end
    end
    if cb.autoLock and os.clock() - AF.lastLock > 3 and rootDist <= (C.LockOnRange or 18) then
        AF.lastLock = os.clock()
        lockOnKey(C)
    end

    -- สตามินา: ต่ำกว่าเกณฑ์ → โหมดพัก (ถอย/กัน/สวนเท่านั้น) จนฟื้นถึงเกณฑ์
    local sf = X.stamFrac(me)
    if cb.restOn and sf and not cb.stamLock then
        if sf < cb.restBelow then AF.resting = true elseif sf >= cb.restUntil then AF.resting = false end
    else
        AF.resting = false
    end

    local pick, band, rows = planAttack(C, me, tgt, part)
    AF.rows = rows
    local gs = X.scanTarget(tgt)
    local head = ("เป้า %s | ห่างราก %.1f | ย่าน: %s | สตามินา %s | เป้า: %s หัว%.0f ตัว%.0f ขา%.0f%s"):format(tgt.Name, rootDist, band,
        sf and ("%.0f%%"):format(sf * 100) or "?", gs.guardTxt, gs.head * 100, gs.body * 100, gs.legs * 100, gs.rocked and " มึน" or "")
    head = head .. " | แผน: " .. (cb.bodyPlan and (X.bodyPhase(tgt) == "body" and "ลำตัวก่อน" or "หาหัว") or "-")
    AF.report = head .. "\n" .. rowsText(rows)

    -- จังหวะเค้าเตอร์ / ท่าของเป้าที่กำลังมา
    local ctr = AF.counter
    if ctr and now > ctr.to then AF.counter, ctr = nil, nil end
    local counterNow = ctr ~= nil and ctr.tgt == tgt and now >= ctr.from and now >= AF.readyAt
    local th = AF.threat
    local incoming = th ~= nil and th.attacker == tgt and now < th.endAt

    -- จับล็อก (Clinch / Takedown)
    if cb.grabOn and cb.api.grab and not incoming and now - AF.lastGrab > cb.grabEvery and now >= AF.readyAt and not AF.resting then
        local gk, gwhy = X.grabReason(tgt, rootDist, ctr, counterNow)
        if gk then
            AF.lastGrab = now
            X.setMove(nil)
            local ok, e = cb.api.grab(gk)
            cb.status = ok and ("%s: %s"):format(gk, gwhy) or ("%s ไม่ได้ (%s): %s"):format(gk, gwhy, tostring(e))
            if ok then AF.counter = nil AF.readyAt = os.clock() + 0.6 AF.nextAt = AF.readyAt end
            return
        end
    end

    local cp
    if counterNow then
        local punchy = ctr.kind == "straight" or ctr.kind == "hook" or ctr.kind == "overhand" or ctr.kind == "uppercut"
        if punchy and math.random() < cb.counterKick then cp = X.bestKick(rows, false) end -- หลบหมัดแล้วสวนก้านคอ
        cp = cp or X.choose(rows, X.COUNTER_PREFER[AF.counterBias or "Block"], true, sf)
        if cp and cp.kind == "kick" and not cp.sig then cp.forceH = "high" end
    end
    counterNow = cp ~= nil
    if cp then
        pick, band = cp, "เค้าเตอร์ (" .. tostring(AF.counterBias or "-") .. ")"
    elseif AF.resting then
        -- ถอยออกนอกระยะ รอสตามินาฟื้น
        local far = 0
        for _, r in ipairs(rows) do if r.reach and r.reach + r.cap > far then far = r.reach + r.cap end end
        local away = (root.Position - part.Position) * Vector3.new(1, 0, 1)
        if rootDist < far + 2.5 and away.Magnitude > 0.1 then
            X.setMove(away.Unit, root.Position + away.Unit * 4, true)
            cb.status = ("พักสตามินา %.0f%% → ถอย (ฟื้นถึง %.0f%% ค่อยบุก)"):format(sf * 100, cb.restUntil * 100)
        else
            X.setMove(nil)
            cb.status = ("พักสตามินา %.0f%% (รอ %.0f%%)"):format(sf * 100, cb.restUntil * 100)
        end
        if cb.face then faceTo(part.Position) end
        return
    elseif incoming and pick then
        -- เป้ากำลังออกท่า: ถ้าท่าเราเร็วกว่าให้ชิงตีก่อน ไม่งั้นรอให้ท่าเขาผ่าน (ระบบป้องกันจัดการ) แล้วสวน
        local left = th.hitAt - now - X.ping()
        local fast = X.choose(rows, nil, true, sf)
        if cb.beatOn and fast and (fast.M.Windup or 0.2) + 0.03 < left then
            pick, band = fast, "ชิงตีก่อน " .. th.name
        else
            X.setMove(nil)
            cb.status = ("อ่านท่า %s [%s] → รอสวน (%.2fs)"):format(th.name, th.kind, math.max(0, th.endAt - now))
            return
        end
    end

    -- คอมโบ: ต่อท่าถัดไปทันทีที่ท่าก่อนหน้าเข้าช่วงดึงกลับ / เปิดคอมโบใหม่เมื่อบุกเอง
    local chain = false
    if not cp and AF.combo then
        if incoming or AF.resting or os.clock() > (AF.comboUntil or 0) then
            AF.combo = nil
        else
            local stp = AF.combo[1]
            local row = X.rowByName(rows, stp.n)
            if not (row and row.how and row.gap <= row.cap) then
                AF.combo = nil
            elseif os.clock() < (AF.comboAt or 0) then
                X.setMove(nil)
                return
            else
                table.remove(AF.combo, 1)
                if #AF.combo == 0 then AF.combo = nil end
                row.forceH = stp.h
                pick, band, chain = row, "คอมโบ", true
            end
        end
    elseif not cp and pick and not AF.resting and not incoming and (sf == nil or sf > 0.45)
        and os.clock() >= AF.nextAt and math.random() < cb.comboRate then
        local c = X.startCombo(rows, me)
        if c then pick, band = c, "เริ่มคอมโบ" end
    end

    if not pick then
        -- ไม่มีท่าไหนถึง → เดินเข้า เป้าหมายคือให้ท่าที่สั้นสุดถึง
        local need
        for _, r in ipairs(rows) do
            if r.gap and r.how and (not need or r.gap < need) then need = r.gap end
        end
        if cb.approach and (need == nil or need > 0) then
            local dir = (part.Position - root.Position) * Vector3.new(1, 0, 1)
            if dir.Magnitude > 0.1 then X.setMove(dir.Unit, part.Position) end
            cb.status = ("ไกลไป (ขาดอีก %s stud) → เดินเข้า [%s] | %s"):format(need and ("%.1f"):format(need) or "?", MV.cur, head)
        else
            X.setMove(nil)
            cb.status = ("ไม่มีท่าที่ถึง/ใช้ได้ | %s"):format(head)
        end
        if cb.face then faceTo(part.Position) end
        return
    end

    X.setMove(nil)
    if os.clock() < AF.nextAt and not counterNow and not chain then return end
    if counterNow then AF.counter = nil end
    local M = pick.M
    AF.last = pick.name
    X.shot(tgt, pick.name, (band == "คอมโบ" or band == "เริ่มคอมโบ") and AF.comboKey or nil)
    cb.busy = true
    local ok, res, why, height = pcall(X.execute, C, pick, tgt, part, root)
    cb.busy = false
    if not ok then cb.status = "error: " .. tostring(res) return end
    AF.readyAt = os.clock() + (M.Windup or 0.2) + (M.Active or 0.2) + (M.Recover or 0.3)
    AF.nextAt = AF.readyAt + cb.interval
    -- ท่าถัดไปของคอมโบ: กดตอนท่านี้เริ่มดึงกลับ (เกมมีค่า Chain ให้ท่าต่อเนื่อง)
    if AF.combo then AF.comboAt = os.clock() + (M.Windup or 0.2) + (M.Active or 0.2) + (M.Recover or 0.3) * 0.35 end
    if res then
        cb.status = ("ออก %s%s (%s) ระยะ %.1f ขาด %+.1f | %s"):format(pick.name, height == "high" and " สูง" or height == "low" and " ต่ำ" or height == "body" and " ลำตัว" or "",
            pick.how, pick.d, pick.gap, band)
    else
        cb.status = tostring(why)
    end
end

function combatShutdown()
    cb.blockOn, cb.strikeOn = false, false
    X.setMove(nil)
    if cb.blocking then fireBlock(false) end
end

task.spawn(function()
    while alive and not window._destroyed do
        local now = os.clock()
        if cb.blocking and now >= cb.blockUntil then fireBlock(false) end
        if cb.strikeOn then
            local ok, err = pcall(fightStep)
            if not ok then cb.busy = false cb.status = "error: " .. tostring(err) end
        elseif AF.moveDir then
            X.setMove(nil)
        end
        task.wait(0.05)
    end
end)

-- ===== v10 (1): ความจำ AI — นับว่าท่า/คอมโบไหนเข้าจริง แยกตามคู่ต่อสู้ + ลำดับท่าที่ศัตรูชอบต่อกัน บันทึกลงไฟล์ =====
X.HttpService = game:GetService("X.HttpService")
AF.mem = { moves = {}, opp = {}, combos = {}, trans = {}, walk = nil }
AF.memDirty = false

function X.memPath()
    local m = probeFs()
    if m == "none" then return nil end
    return m == "folder" and (FOLDER .. "/AI_Learn.json") or "TripleX_AI_Learn.json"
end

function X.memLoad()
    local p = X.memPath()
    if not p or typeof(readfile) ~= "function" then return end
    local ok, txt = pcall(readfile, p)
    if not ok or type(txt) ~= "string" or #txt < 2 then return end
    local ok2, t = pcall(function() return X.HttpService:JSONDecode(txt) end)
    if not (ok2 and type(t) == "table") then return end
    for _, k in ipairs({ "moves", "opp", "combos", "trans" }) do
        if type(t[k]) == "table" then AF.mem[k] = t[k] end
    end
    if type(t.walk) == "string" and table.find(MV.order, t.walk) then
        AF.mem.walk = t.walk
        MV.works, MV.cur = t.walk, t.walk
        MV.idx = table.find(MV.order, t.walk) or 1
    end
end

function X.memSave(force)
    if not (AF.memDirty or force) then return end
    local p = X.memPath()
    if not p then return end
    AF.mem.walk = MV.works or AF.mem.walk
    local ok, txt = pcall(function() return X.HttpService:JSONEncode(AF.mem) end)
    if ok and pcall(writefile, p, txt) then AF.memDirty = false end
end

function X.bump(t, k, field)
    local e = t[k]
    if not e then e = { n = 0, h = 0 } t[k] = e end
    e[field] += 1
end

-- เรียกตอนเราออกท่า (nameจริงของท่า, comboKey ถ้าอยู่ในคอมโบ)
function X.shot(tgt, name, comboKey)
    local prev = AF.out
    if prev and not prev.done and prev.tgt == tgt then AF.missStreak += 1 end
    local opp = tgt.Name
    AF.out = { tgt = tgt, t = os.clock(), name = name, combo = comboKey, opp = opp }
    if not cb.learnOn then return end
    X.bump(AF.mem.moves, name, "n")
    AF.mem.opp[opp] = AF.mem.opp[opp] or {}
    X.bump(AF.mem.opp[opp], name, "n")
    AF.memDirty = true
end

-- เรียกตอน HitFx ยืนยันว่าท่าเราเข้า
function X.shotHit(out)
    if not (cb.learnOn and out and out.name) then return end
    X.bump(AF.mem.moves, out.name, "h")
    AF.mem.opp[out.opp] = AF.mem.opp[out.opp] or {}
    X.bump(AF.mem.opp[out.opp], out.name, "h")
    if out.combo then X.bump(AF.mem.combos, out.combo, "h") end
    AF.memDirty = true
end

-- ตัวคูณจากอัตราเข้า (ต้องเห็นอย่างน้อย 5 ครั้ง) ใช้ข้อมูลคู่ต่อสู้คนนี้ก่อน แล้วค่อยรวมทุกคน
function X.learnFactor(name, opp)
    if not cb.learnOn then return 1 end
    local e = opp and AF.mem.opp[opp] and AF.mem.opp[opp][name]
    if not (e and e.n >= 5) then e = AF.mem.moves[name] end
    if not (e and e.n >= 5) then return 1 end
    return math.clamp(((e.h + 1) / (e.n + 2)) / 0.45, 0.35, 2.2)
end

function X.comboFactor(key, len)
    if not cb.learnOn then return 1 end
    local e = AF.mem.combos[key]
    if not (e and e.n >= 3) then return 1 end
    return math.clamp(((e.h + 1) / (e.n * len + 2)) / 0.4, 0.35, 2.2)
end

-- ลำดับท่าของศัตรู: trans[คู่ต่อสู้][ท่าก่อน][ท่าถัดไป] = จำนวนครั้ง
function X.recordTrans(opp, prev, nxt)
    if not cb.learnOn then return end
    local T = AF.mem.trans[opp]
    if not T then T = {} AF.mem.trans[opp] = T end
    local row = T[prev]
    if not row then row = {} T[prev] = row end
    row[nxt] = (row[nxt] or 0) + 1
    AF.memDirty = true
end

function X.predict(opp, name)
    local T = AF.mem.trans[opp]
    local row = T and T[name]
    if not row then return nil end
    local tot, best, bn = 0, nil, nil
    for k, c in pairs(row) do
        tot += c
        if not bn or c > bn then best, bn = k, c end
    end
    if tot < 3 then return nil end
    return best, bn / tot, tot
end

function X.bodyHurt(me)
    local b, cap = me:GetAttribute("Body"), me:GetAttribute("BodyCap")
    return type(cap) == "number" and cap < 85 or (type(b) == "number" and b < 80)
end

-- สตามินาเป้าเทียบ MaxStamina ของเกม (100) ไม่ใช่ StaminaMax ที่ลดลงเมื่อโดนลำตัว (dump: 0/8.9)
function X.stamAbs(model)
    local s = model:GetAttribute("Stamina")
    if type(s) ~= "number" then return nil end
    return math.clamp(s / ((AF.data and AF.data.MaxStamina) or 100), 0, 1)
end

X.memLoad()
task.spawn(function()
    while alive and not window._destroyed do
        task.wait(15)
        pcall(X.memSave)
    end
end)
cleanups[#cleanups + 1] = function() pcall(X.memSave, true) end

function X.memText()
    local L = { "=== อัตราเข้าของท่าเรา (รวมทุกคู่ต่อสู้)" }
    for _, k in ipairs(sortedKeys(AF.mem.moves)) do
        local e = AF.mem.moves[k]
        L[#L + 1] = ("  %-16s ออก %d เข้า %d (%.0f%%) ตัวคูณ %.2f"):format(k, e.n, e.h, e.n > 0 and e.h / e.n * 100 or 0, X.learnFactor(k))
    end
    L[#L + 1] = "=== คอมโบ (รอบที่เปิด / หมัดที่เข้ารวม)"
    for _, k in ipairs(sortedKeys(AF.mem.combos)) do
        local e = AF.mem.combos[k]
        L[#L + 1] = ("  %-40s เปิด %d เข้า %d"):format(k, e.n, e.h)
    end
    L[#L + 1] = "=== ท่าถัดไปที่ศัตรูชอบออก (ทาย)"
    for _, opp in ipairs(sortedKeys(AF.mem.trans)) do
        for _, prev in ipairs(sortedKeys(AF.mem.trans[opp])) do
            local nx, p, tot = X.predict(opp, prev)
            if nx then L[#L + 1] = ("  %s: %s → %s %.0f%% (%d ครั้ง)"):format(opp, prev, nx, p * 100, tot) end
        end
    end
    return table.concat(L, "\n")
end

-- ===== v10 (6-8): ดั้มคลินช์ / พื้น / จับขา ครบทุกค่า + ตัวบันทึกสถานะระหว่างสู้ =====
X.GRAPPLE_WORDS = { "ground", "guard", "grapple", "clinch", "lift", "slam", "hook", "back", "catch", "sweep", "single", "drive",
    "escape", "turtle", "mount", "takedown", "shot", "sprawl", "sub", "choke", "scramble", "getup", "down", "knock", "rock", "pin", "top", "pound", "elbow" }

function X.matchesWords(name)
    local l = tostring(name):lower()
    for _, w in ipairs(X.GRAPPLE_WORDS) do if l:find(w, 1, true) then return true end end
    return false
end

-- ไล่ตารางแบบไม่จำกัดจำนวน key (dumpValue เดิมตัดที่ 80)
function X.walkAll(v, ind, depth, maxDepth, out, seen, label)
    if type(v) ~= "table" then
        out[#out + 1] = ind .. label .. scalar(v)
        return
    end
    if seen[v] then out[#out + 1] = ind .. label .. "<cycle>" return end
    if depth >= maxDepth then out[#out + 1] = ind .. label .. "{ ... " .. #sortedKeys(v) .. " keys }" return end
    seen[v] = true
    out[#out + 1] = ind .. label .. "{"
    for _, k in ipairs(sortedKeys(v)) do X.walkAll(v[k], ind .. "  ", depth + 1, maxDepth, out, seen, keyStr(k) .. " = ") end
    out[#out + 1] = ind .. "}"
    seen[v] = nil
end

function X.fnConsts(f)
    local gcon = (debug and debug.getconstants) or envFn("getconstants")
    if not gcon then return "(ไม่มี getconstants)" end
    local ok, cs = pcall(gcon, f)
    if not (ok and type(cs) == "table") then return "(อ่าน constant ไม่ได้)" end
    local t = {}
    for _, c in pairs(cs) do
        if (type(c) == "string" or type(c) == "number") and #t < 90 then t[#t + 1] = tostring(c) end
    end
    return table.concat(t, " ")
end

function X.grappleModule()
    local f = ReplicatedStorage:FindFirstChild("Combat")
    local m = f and f:FindFirstChild("Grapple")
    if not (m and m:IsA("ModuleScript")) then return nil end
    local ok, G = pcall(require, m)
    return ok and type(G) == "table" and G or nil
end

-- สถานะการจับตอนนี้จาก Combat.Grapple (ฟังก์ชันอ่านอย่างเดียวที่สคริปต์ใช้อยู่แล้ว)
function X.grappleState(me, tgt)
    local G = X.grappleModule()
    if not G then return "Combat.Grapple อ่านไม่ได้" end
    local parts = {}
    local function q(fname, ...)
        if type(G[fname]) ~= "function" then return end
        local r = table.pack(pcall(G[fname], ...))
        if not r[1] then return end
        local vals = {}
        for i = 2, r.n do vals[#vals + 1] = typeof(r[i]) == "Instance" and r[i].Name or scalar(r[i]) end
        parts[#parts + 1] = fname .. "=" .. table.concat(vals, ",")
    end
    q("holding", me) q("heldBy", me) q("lifting", me) q("takedown", me)
    if tgt then q("holding", tgt) q("heldBy", tgt) end
    local held = type(G.holding) == "function" and select(2, pcall(G.holding, me)) or nil
    if held then q("raised", me, held) q("drop", me) end
    return table.concat(parts, " | ")
end

function X.dumpGrapple()
    local L = { "# TripleX Grapple/Ground/Catch Dump  " .. os.date("%Y-%m-%d %H:%M:%S") }
    local function add(s) L[#L + 1] = s end
    local C = loadGameData()
    if C then
        add("\n=== CombatConfig: ชื่อ key ทั้งหมด (ชนิด)")
        local ks = {}
        for _, k in ipairs(sortedKeys(C)) do ks[#ks + 1] = tostring(k) .. "(" .. type(C[k]) .. ")" end
        add(table.concat(ks, " "))
        add("\n=== CombatConfig: ค่าที่เกี่ยวกับ คลินช์/พื้น/จับขา/ยก/ทุ่ม/ล้ม (ครบทุก key)")
        for _, k in ipairs(sortedKeys(C)) do
            if X.matchesWords(k) and type(C[k]) ~= "function" then X.walkAll(C[k], "", 0, 5, L, {}, tostring(k) .. " = ") end
        end
        add("\n=== CombatConfig: ฟังก์ชันที่เกี่ยวข้อง (constants)")
        for _, k in ipairs(sortedKeys(C)) do
            if type(C[k]) == "function" then add(tostring(k) .. "() | " .. X.fnConsts(C[k])) end
        end
    end
    local G = X.grappleModule()
    add("\n=== Combat.Grapple (ทุก key)")
    if G then
        for _, k in ipairs(sortedKeys(G)) do
            local v = G[k]
            if type(v) == "function" then
                local nparams = "?"
                pcall(function() nparams = tostring(debug.info(v, "a")) end)
                add(("%s(%s) | %s"):format(tostring(k), nparams, X.fnConsts(v)))
            else
                X.walkAll(v, "", 0, 3, L, {}, tostring(k) .. " = ")
            end
        end
    else
        add("อ่านไม่ได้")
    end
    local cf = ReplicatedStorage:FindFirstChild("Combat")
    if cf then
        add("\n=== ReplicatedStorage.Combat: ลูกทั้งหมด")
        local names = {}
        for _, c in ipairs(cf:GetChildren()) do names[#names + 1] = c.Name .. "[" .. c.ClassName .. "]" end
        table.sort(names)
        add(table.concat(names, " "))
        add("\n=== โมดูล Combat ที่ชื่อเกี่ยวกับพื้น/คลินช์ (key + ชนิด + constants ของฟังก์ชัน)")
        for _, c in ipairs(cf:GetChildren()) do
            if c:IsA("ModuleScript") and c.Name ~= "Grapple" and c.Name ~= "CombatConfig" and X.matchesWords(c.Name) then
                local ok, Mm = pcall(require, c)
                add("--- " .. c.Name)
                if ok and type(Mm) == "table" then
                    for _, k in ipairs(sortedKeys(Mm)) do
                        local v = Mm[k]
                        if type(v) == "function" then add("  " .. tostring(k) .. "() | " .. X.fnConsts(v))
                        else X.walkAll(v, "  ", 0, 2, L, {}, tostring(k) .. " = ") end
                    end
                else
                    add("  require ไม่ได้: " .. tostring(Mm))
                end
            end
        end
        local rf = cf:FindFirstChild("Remotes")
        if rf then
            add("\n=== Combat.Remotes")
            local rs = {}
            for _, c in ipairs(rf:GetChildren()) do rs[#rs + 1] = c.Name .. "[" .. c.ClassName .. "]" end
            table.sort(rs)
            add(table.concat(rs, " "))
        end
    end
    local ps = player:FindFirstChild("PlayerScripts")
    if ps then
        add("\n=== PlayerScripts")
        local ns = {}
        for _, c in ipairs(ps:GetChildren()) do ns[#ns + 1] = c.Name .. "[" .. c.ClassName .. "]" end
        table.sort(ns)
        add(table.concat(ns, " "))
    end
    -- โค้ดฝั่ง client ที่จัดการคลินช์/พื้น: ฟังก์ชันใน getgc ที่มี constant ของรีโมต Grapple
    local gg = envFn("getgc")
    local gcon = (debug and debug.getconstants) or envFn("getconstants")
    if gg and gcon then
        add("\n=== โค้ด client ที่ส่ง Grapple/GetUp (getgc → constants)")
        local okg, list = pcall(gg, false)
        local n = 0
        if okg and type(list) == "table" then
            for _, f in ipairs(list) do
                if n >= 40 then break end
                if type(f) == "function" then
                    local okc, cs = pcall(gcon, f)
                    if okc and type(cs) == "table" then
                        local hit = false
                        for _, c in pairs(cs) do
                            if c == "Grapple" or c == "GetUp" or c == "lift" or c == "slam" or c == "hooks" or c == "backtake" or c == "ground" or c == "single" or c == "drive" then hit = true break end
                        end
                        if hit then
                            local src = "?"
                            pcall(function() src = tostring(debug.info(f, "s")) .. ":" .. tostring(debug.info(f, "l")) .. " " .. tostring(debug.info(f, "n")) end)
                            if src:find("Players%.") or src:find("ReplicatedStorage") or src:find("StarterPlayer") then -- ตัดโค้ดของสคริปต์เราเอง
                                n += 1
                                add(src .. " | " .. X.fnConsts(f))
                            end
                        end
                    end
                end
            end
        end
        if n == 0 then add("(ไม่เจอ)") end
    end
    local root, me = myRoot()
    local tgt = root and nearestTarget(root, 30)
    add("\n=== สถานะตอนนี้")
    add("ตัวเรา FightState=" .. tostring(me and fightState(me)) .. " | เป้า " .. tostring(tgt and tgt.Name) .. " FightState=" .. tostring(tgt and fightState(tgt)))
    if me then add(X.grappleState(me, tgt)) end
    local t = IN.touch()
    if t then add("TouchInput.spots = " .. sline(t.spots, 3, {})) end
    if #X.R.buf > 0 then
        add("\n=== บันทึกสถานะล่าสุด (" .. #X.R.buf .. " บรรทัด)")
        for _, l in ipairs(X.R.buf) do add(l) end
    end
    return writeOut("Grapple_Dump.txt", table.concat(L, "\n"))
end

-- ตัวบันทึกระหว่างสู้: FightState / Attribute ที่เปลี่ยน / สถานะการจับ / มินิเกม (TouchInput.spots) / ข้อความบนจอ / รีโมตขาเข้า
X.R = { on = false, buf = {}, conns = {}, prevAttr = {}, prevGrab = "", prevSpots = "", prevStatus = "", seenText = {}, t0 = 0, wasSpy = false }
X.NOISY_ATTR = { DamageLook = true, FaceShape = true }

function X.recLog(s)
    local R = X.R
    if #R.buf >= 4000 then table.remove(R.buf, 1) end
    R.buf[#R.buf + 1] = ("%6.2f %s"):format(os.clock() - R.t0, s)
end

function X.diffAttrs(tag, model)
    local R = X.R
    local ok, a = pcall(function() return model:GetAttributes() end)
    if not ok then return end
    local prev = R.prevAttr[model] or {}
    for k, v in pairs(a) do
        if not X.NOISY_ATTR[k] and prev[k] ~= v then
            local pv = prev[k]
            local small = type(v) == "number" and type(pv) == "number" and math.abs(v - pv) < 1 and k ~= "Rocked" and k ~= "Signature"
            if not small then X.recLog(("%s.%s: %s → %s"):format(tag, k, scalar(pv), scalar(v))) prev[k] = v end
            if prev[k] == nil then prev[k] = v end
        end
    end
    for k in pairs(prev) do if a[k] == nil then X.recLog(("%s.%s ถูกลบ"):format(tag, k)) prev[k] = nil end end
    R.prevAttr[model] = prev
end

function X.recStart()
    local R = X.R
    if R.on then return end
    ensureCombat()
    R.on, R.t0, R.buf, R.prevAttr, R.seenText = true, os.clock(), {}, {}, {}
    local rf = ReplicatedStorage:FindFirstChild("Combat")
    rf = rf and rf:FindFirstChild("Remotes")
    if rf then
        for _, r in ipairs(rf:GetChildren()) do
            if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
                R.conns[#R.conns + 1] = r.OnClientEvent:Connect(function(...)
                    local a = table.pack(...)
                    local t = {}
                    for i = 1, math.min(a.n, 8) do t[#t + 1] = sline(a[i], 2, {}) end
                    X.recLog("<- " .. r.Name .. "(" .. table.concat(t, ", ") .. ")")
                end)
            end
        end
    end
    -- ขาออก: เปิด Remote Spy ชั่วคราว (ถ้า executor มี hookmetamethod)
    R.wasSpy = spy.on
    if hookAvailable then spy.on = true end
    X.recLog("เริ่มบันทึก")
    task.spawn(function()
        local lastGui = 0
        while R.on and alive do
            pcall(function()
                local root, me = myRoot()
                local tgt = root and nearestTarget(root, 30)
                if me then X.diffAttrs("เรา", me) end
                if tgt then X.diffAttrs("เป้า(" .. tgt.Name .. ")", tgt) end
                if me then
                    local gs = X.grappleState(me, tgt)
                    if gs ~= R.prevGrab then R.prevGrab = gs X.recLog("จับ: " .. gs) end
                end
                local t = IN.touch()
                if t then
                    local sp = sline(t.spots, 3, {})
                    if sp ~= R.prevSpots then R.prevSpots = sp X.recLog("spots: " .. sp) end
                end
                if cb.status ~= R.prevStatus then R.prevStatus = cb.status X.recLog("AI: " .. tostring(cb.status)) end
                -- ข้อความบนจอ (เช่น TAP LIFT IN THE GOLD / ON THE LEGS)
                if os.clock() - lastGui > 0.5 then
                    lastGui = os.clock()
                    local pg = player:FindFirstChild("PlayerGui")
                    if pg then
                        for _, d in ipairs(pg:GetDescendants()) do
                            if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and d.Text ~= "" and #d.Text <= 80 then
                                local txt = d.Text
                                local caps = select(2, txt:gsub("%u", ""))
                                if caps >= 6 and (not R.seenText[txt] or os.clock() - R.seenText[txt] > 3) then
                                    R.seenText[txt] = os.clock()
                                    X.recLog(("จอ: \"%s\" (%s)"):format(txt, d:GetFullName():gsub("^Players%.[^%.]+%.PlayerGui%.", "")))
                                end
                            end
                        end
                    end
                end
            end)
            task.wait(0.2)
        end
    end)
end

function X.recStop()
    local R = X.R
    if not R.on then return false, "ยังไม่ได้เปิด" end
    R.on = false
    for _, c in ipairs(R.conns) do pcall(function() c:Disconnect() end) end
    R.conns = {}
    X.recLog("หยุดบันทึก")
    local L = { "# TripleX GrappleLog  " .. os.date("%Y-%m-%d %H:%M:%S") }
    for _, l in ipairs(R.buf) do L[#L + 1] = l end
    if hookAvailable then
        L[#L + 1] = "\n=== Remote Spy ช่วงที่บันทึก (ขาออก/ขาเข้าทั้งหมด 400 บรรทัดล่าสุด)"
        L[#L + 1] = spyText(400)
    else
        L[#L + 1] = "\n(executor ไม่มี hookmetamethod: ไม่มีรีโมตขาออก)"
    end
    spy.on = R.wasSpy
    return writeOut("GrappleLog.txt", table.concat(L, "\n"))
end
cleanups[#cleanups + 1] = function() if X.R.on then pcall(X.recStop) end end


-- ----- ดั้มความรู้ของ AI (ท่าทั้งหมด / ปุ่ม / สตามินา / ท่าที่ยังไม่รู้จัก / วิธีเดิน) -----
function X.dumpAI()
    local C = loadGameData()
    local L = { "# TripleX AI Knowledge  " .. os.date("%Y-%m-%d %H:%M:%S") }
    local function add(s) L[#L + 1] = s end
    if C then
        add("\n=== ท่าทั้งหมดใน CombatConfig.Moves (ประเภทที่ AI จัดให้)")
        for _, name in ipairs(sortedKeys(C.Moves)) do
            local M = C.Moves[name]
            local f = {}
            if type(M) == "table" then
                for _, k in ipairs(sortedKeys(M)) do f[#f + 1] = keyStr(k) .. "=" .. sline(M[k], 1, {}) end
            else
                f[1] = scalar(M)
            end
            add(("%-16s [%s] %s"):format(tostring(name), X.kind(M, name), table.concat(f, " ")))
        end
        add("\n=== CombatConfig.Keys (action → ปุ่ม)")
        if type(C.Keys) == "table" then
            for _, action in ipairs(sortedKeys(C.Keys)) do
                local ks = {}
                local v = C.Keys[action]
                if type(v) == "table" then for _, k in ipairs(v) do ks[#ks + 1] = tostring(k) end else ks[1] = tostring(v) end
                add(("%-16s %s%s"):format(tostring(action), table.concat(ks, ", "), C.Moves[action] and "  (ท่า)" or ""))
            end
        else
            add("(ไม่มี C.Keys)")
        end
        X.modSpec(C, "low")
        add(("ปุ่มตัวปรับที่ AI หาเจอ: ต่ำ=%s สูง=%s"):format(tostring(AF.mods and AF.mods.low), tostring(AF.mods and AF.mods.high)))
        add("\n=== ค่าที่เกี่ยวกับสตามินา / Slip / Block / Grapple")
        for _, k in ipairs(sortedKeys(C)) do
            local lk = tostring(k):lower()
            if lk:find("stam") or lk:find("slip") or lk:find("block") or lk:find("guard") or lk:find("regen") or lk:find("grapple") or lk:find("counter") or lk:find("parry") or lk:find("catch") then
                dumpValue(C[k], "", 0, 3, {}, L, tostring(k) .. " = ")
            end
        end
    else
        add("อ่าน CombatConfig ไม่ได้: " .. tostring(AF.dataErr))
    end
    add("\n=== ท่าของศัตรูที่เห็นจริง (เรียนรู้ระหว่างสู้)")
    for _, name in ipairs(sortedKeys(AF.learn)) do
        local l = AF.learn[name]
        add(("%-16s [%s] เห็น %d ครั้ง | โดน %d | Move→โดน เฉลี่ย %s | %s"):format(name, l.kind, l.n, l.hitN,
            l.hitN > 0 and ("%.2fs"):format(l.hitSum / l.hitN) or "-", l.known and "มีใน config" or "ไม่มีใน config (ใช้เวลาที่เรียนรู้)"))
    end
    local root, me = myRoot()
    local function attrs(model, title)
        add("\n=== Attribute: " .. title)
        if not model then add("-") return end
        local ok, a = pcall(function() return model:GetAttributes() end)
        if ok then for _, k in ipairs(sortedKeys(a)) do add(("  %s = %s"):format(tostring(k), scalar(a[k]))) end end
    end
    attrs(me, "ตัวเรา")
    local tgt = root and nearestTarget(root, 60)
    attrs(tgt, "เป้าใกล้สุด " .. (tgt and tgt.Name or "-"))
    add("\n=== การเดิน")
    add(("วิธีตอนนี้ %s | วิธีที่เดินได้จริง %s | สลับเพราะไม่ขยับ %d ครั้ง | ControlModule %s | patched %s | TouchInput %s | keypress %s | VIM %s"):format(
        MV.cur, tostring(MV.works), MV.fails, X.controls() and "เจอ" or "ไม่เจอ", tostring(MV.patched), IN.touch() and "เจอ" or "ไม่เจอ",
        IN.keypress and "มี" or "ไม่มี", X.VIM and "มี" or "ไม่มี"))
    add(("stick hook %s | ชนิดค่าที่ stick() คืน %s"):format(tostring(MV.stickPatched), tostring(MV.stickType)))
    -- ค้นโค้ดเดินของเกม: ฟังก์ชันใน getgc ที่มี constant MoveUp/MoveDown/stick
    local gg = envFn("getgc")
    local gcon = (debug and debug.getconstants) or envFn("getconstants")
    if gg and gcon then
        add("=== โค้ดเดินของเกม (getgc → constants)")
        local n = 0
        local okg, list = pcall(gg, false)
        if okg and type(list) == "table" then
            for _, f in ipairs(list) do
                if n >= 15 then break end
                if type(f) == "function" then
                    local okc, cs = pcall(gcon, f)
                    if okc and type(cs) == "table" then
                        local hit = false
                        for _, c in pairs(cs) do
                            if c == "MoveUp" or c == "MoveDown" or c == "stick" or c == "MoveLeft" then hit = true break end
                        end
                        if hit then
                            n += 1
                            local src = "?"
                            pcall(function() src = tostring(debug.info(f, "s")) .. ":" .. tostring(debug.info(f, "l")) .. " " .. tostring(debug.info(f, "n")) end)
                            local strs = {}
                            for _, c in pairs(cs) do
                                if type(c) == "string" and #strs < 80 then strs[#strs + 1] = c end
                            end
                            add(src .. " | " .. table.concat(strs, " "))
                        end
                    end
                end
            end
        end
        if n == 0 then add("(ไม่เจอ)") end
    else
        add("executor ไม่มี getgc/getconstants")
    end
    local t = IN.touch()
    if t then
        for _, k in ipairs({ "look", "on", "bout", "spots" }) do add(("TouchInput.%s = %s"):format(k, sline(t[k], 1, {}))) end
        local ks = {}
        for k, v in pairs(t) do ks[#ks + 1] = tostring(k) .. (type(v) == "function" and "()" or "") end
        table.sort(ks)
        add("TouchInput: " .. table.concat(ks, " "))
    end
    add(("\nตีเข้า %d | ตีไม่เข้าติดกัน %d | ส่ง Move %d Strike %d Block %d input %d"):format(AF.landed, AF.missStreak, cb.sent.move, cb.sent.strike, cb.sent.block, cb.sent.input))
    add("\n" .. X.memText())
    local ok, where = writeOut("AI_Knowledge.txt", table.concat(L, "\n"))
    return ok, where
end

-- ----- HUD สถานะบนจอ (ไม่ผูกกับ UI ตัวไหน) -----
local hud = {}
local function setHud(on)
    if on and not hud.gui then
        local parent = __txPick()
        if not parent then return end
        local sg = Instance.new("ScreenGui")
        sg.Name = "MKN_" .. math.random(1000, 99999)
        sg.ResetOnSpawn = false
        sg.IgnoreGuiInset = true
        sg.DisplayOrder = 1999999
        local l = Instance.new("TextLabel")
        l.AnchorPoint = Vector2.new(1, 0)
        l.Position = UDim2.new(1, -8, 0, 64)
        l.Size = UDim2.fromOffset(330, 0)
        l.AutomaticSize = Enum.AutomaticSize.Y
        l.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        l.BackgroundTransparency = 0.45
        l.TextColor3 = Color3.new(1, 1, 1)
        l.TextWrapped = true
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextYAlignment = Enum.TextYAlignment.Top
        l.Font = Enum.Font.Code
        l.TextSize = 11
        l.Text = "Auto Fight"
        l.Parent = sg
        sg.Parent = parent
        hud.gui, hud.label = sg, l
    end
    if hud.gui then hud.gui.Enabled = on == true end
end
cleanups[#cleanups + 1] = function() if hud.gui then pcall(function() hud.gui:Destroy() end) end end
task.spawn(function()
    while alive and not window._destroyed do
        if hud.label and hud.gui and hud.gui.Enabled then
            pcall(function()
                local th = AF.threat
                local thTxt = (th and os.clock() - th.t < 2 and ("%s [%s]"):format(th.name, th.kind) or "-")
                    .. (AF.pred and os.clock() - AF.pred.t < 2 and (" → คาดต่อ %s %.0f%%"):format(AF.pred.name, AF.pred.p * 100) or "")
                hud.label.Text = ("Auto Fight  ตี:%s ป้องกัน:%s  เดิน:%s%s\n%s\nท่าเป้า: %s | ป้องกันล่าสุด: %s | เข้า %d พลาดติด %d%s\n---\n%s"):format(
                    cb.strikeOn and "เปิด" or "ปิด", cb.blockOn and "เปิด" or "ปิด", MV.cur, MV.works and ("(ได้:" .. MV.works .. ")") or "",
                    cb.status, thTxt, AF.lastDef, AF.landed, AF.missStreak, AF.resting and " | พัก" or "", AF.report)
            end)
        end
        task.wait(0.25)
    end
end)
setHud(cb.hud)

-- ----- UI -----
cardCombat = T.fight:Card({ Title = "สถานะต่อสู้", Value = "ปิด", Description = "ส่ง/รับ Block, Move, Strike และ HitFx ของเรา", Accent = "None", Icon = "shield-alert" })
cardHits = T.fight:Card({ Title = "HitFx ที่เป็นของเรา", Value = "0", Description = "arg3 true/false (ยังไม่ยืนยันความหมาย ตัวอย่างใน log: Strike speed=8 ให้ true)", Accent = "None", Icon = "activity" })

local uiNotify = notify
local function setStrike(v)
    cb.strikeOn = v == true
    if cb.strikeOn then
        local ok, err = ensureCombat()
        if not ok then
            cb.strikeOn = false
            uiNotify("Warning", "ต่อสู้", tostring(err), 4)
            return
        end
        AF.fmSent = false
        MV.idx, MV.cur, MV.lastPos = 1, cb.moveMethod ~= "auto" and cb.moveMethod or MV.works or "key", nil
    else
        X.setMove(nil)
    end
end
local function setBlock(v)
    cb.blockOn = v == true
    if cb.blockOn then
        local ok, err = ensureCombat()
        if not ok then
            cb.blockOn = false
            uiNotify("Warning", "ต่อสู้", tostring(err), 4)
        end
    elseif cb.blocking then
        fireBlock(false)
    end
end
function IN.copyJoints()
    local root, me = myRoot()
    if not me then return uiNotify("Warning", "ข้อต่อ", "ไม่พบตัวละคร", 3) end
    local L = { "ตัวละคร: " .. me:GetFullName(), "--- ข้อต่อ (AnimationConstraint/Motor6D) ---" }
    local parts = {}
    for _, d in ipairs(me:GetDescendants()) do
        if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then
            L[#L + 1] = ("%s [%s] ใต้ %s"):format(d.Name, d.ClassName, d.Parent and d.Parent.Name or "?")
        elseif d:IsA("BasePart") then
            parts[#parts + 1] = ("%s(%.1f,%.1f,%.1f)"):format(d.Name, d.Size.X, d.Size.Y, d.Size.Z)
        end
    end
    L[#L + 1] = "--- ชิ้นส่วน ---"
    L[#L + 1] = table.concat(parts, " ")
    L[#L + 1] = ("Attr Thigh=%s Shin=%s"):format(tostring(me:GetAttribute("Thigh")), tostring(me:GetAttribute("Shin")))
    local ok = copyText(table.concat(L, "\n"))
    uiNotify(ok and "Success" or "Info", "ข้อต่อ", ok and "คัดลอกแล้ว (ส่งกลับมาได้เลย)" or "executor ไม่มี setclipboard", 4)
end
local function copyRange()
    local C = loadGameData()
    local root, me = myRoot()
    if not (C and root and me) then return uiNotify("Warning", "ตารางระยะ", "อ่านข้อมูลเกม/ตัวละครไม่ได้", 3) end
    local tgt = nearestTarget(root, 60)
    local part = tgt and (tgt:FindFirstChild(cb.partName) or tgt:FindFirstChild("HumanoidRootPart"))
    if not part then return uiNotify("Warning", "ตารางระยะ", "ไม่มีเป้าในรัศมี 60 stud", 3) end
    local _, band, rows = planAttack(C, me, tgt, part)
    local text = ("เป้า %s ย่าน %s | เดิน %s (ได้จริง %s)\n%s"):format(tgt.Name, band, MV.cur, tostring(MV.works), rowsText(rows))
    local ok = copyText(text)
    uiNotify(ok and "Success" or "Info", "ตารางระยะ", ok and "คัดลอกแล้ว (ส่งกลับมาเพื่อปรับ)" or text, 6)
end

local MODE_MAP = { [MODE_AUTO] = "auto", [MODE_INPUT] = "input", [MODE_REMOTE] = "remote" }

-- สร้างปุ่มชุดเดียวกันให้ทั้ง Prism และ AstraUI: S(ชื่อส่วน, ฝั่ง) คืน section ที่มี Toggle/Slider/Dropdown/Button
-- ใส่ทั้ง Desc (Prism) และ Description + Id (AstraUI) ไลบรารีที่ไม่ใช้คีย์นั้นจะข้ามไป
local function buildFightControls(S)
    local a = S("ออโต้ต่อสู้ (AI)", "Left")
    a:Toggle({ Id = "af-strike", Name = "เปิดออโต้ต่อสู้", Desc = "เดินหาเป้า เลือก ต่อย/เตะสูง/เตะต่ำ/เข่า ตามระยะ สวน/จับล็อกตามจังหวะ", Description = "เดินหาเป้า เลือก ต่อย/เตะสูง/เตะต่ำ/เข่า ตามระยะจริง ชิงตี/เค้าเตอร์/จับล็อกตามจังหวะ", Default = false, Callback = setStrike })
    a:Toggle({ Id = "af-block", Name = "ป้องกันอัตโนมัติ (อ่านท่าศัตรู)", Desc = "สแกนท่าที่เล็งมา แล้วหลบ/กันตามประเภทท่า", Description = "สแกนท่าที่เล็งมา (หมัดตรง/ฮุก/อัปเปอร์/เตะสูง/เตะต่ำ/เข่า/จับ) แล้วเลือกหลบทิศที่เหมาะหรือกัน ตามเวลาที่เหลือและสตามินา", Default = false, Callback = setBlock })
    a:Dropdown({ Id = "af-def", Name = "วิธีป้องกัน", Options = { DEF_SMART, DEF_SLIP, DEF_BLOCK }, Default = cb.defMode, Callback = function(c) cb.defMode = c end })
    a:Toggle({ Id = "af-learn", Name = "เรียนรู้ท่าที่เข้า + ทายท่าต่อไปของศัตรู (บันทึกลงไฟล์)", Default = true, Callback = function(v) cb.learnOn = v == true end })
    a:Toggle({ Id = "af-bodyplan", Name = "แผนตีลำตัวก่อน แล้วค่อยหาหัว", Default = true, Callback = function(v) cb.bodyPlan = v == true end })
    a:Toggle({ Id = "af-snap", Name = "ศัตรูออกหมัด → แตะก้านคอสวน", Default = true, Callback = function(v) cb.snapOn = v == true end })
    a:Toggle({ Id = "af-counter", Name = "เค้าเตอร์ช่วงศัตรูดึงท่ากลับ", Default = true, Callback = function(v) cb.counterOn = v == true end })
    a:Toggle({ Id = "af-beat", Name = "ชิงตีก่อนถ้าท่าเราเร็วกว่า", Default = true, Callback = function(v) cb.beatOn = v == true end })
    a:Toggle({ Id = "af-grab", Name = "จับล็อกอัตโนมัติ (สวนเตะ/เป้ามึน/เป้าเหนื่อย/การ์ดแน่น)", Default = true, Callback = function(v) cb.grabOn = v == true end })
    a:Toggle({ Id = "af-catch", Name = "จับขาเตะ (กด Grab ตอนเตะกลาง/ต่ำมาถึง) · ทดลอง", Default = true, Callback = function(v) cb.catchOn = v == true end })
    a:Toggle({ Id = "af-checklow", Name = "เตะต่ำมา → กันต่ำ (เช็คเตะ) · ทดลอง", Default = true, Callback = function(v) cb.checkLow = v == true end })
    a:Toggle({ Id = "af-guard", Name = "อ่านการ์ด/แผลของเป้า แล้วเลือกจุดตี", Default = true, Callback = function(v) cb.readGuard = v == true end })
    a:Toggle({ Id = "af-sig", Name = "ใช้ท่า Signature ที่ติดตั้ง (ปุ่ม R)", Default = true, Callback = function(v) cb.sigOn = v == true end })
    a:Toggle({ Id = "af-shove", Name = "โดนจับ → Shove หนีอัตโนมัติ", Default = true, Callback = function(v) cb.shoveOn = v == true end })
    a:Toggle({ Id = "af-ground", Name = "เป้าล้ม → ลงพื้นตาม", Default = false, Callback = function(v) cb.groundOn = v == true end })
    a:Dropdown({ Id = "af-style", Name = "ชุดท่า", Options = { STYLE_AUTO, STYLE_ARMS, STYLE_LEGS }, Default = cb.style, Callback = function(c) cb.style = c end })
    a:Dropdown({ Id = "af-mode", Name = "วิธีออกท่า", Desc = "กดปุ่มจริง = เกมเล่นแอนิเมชัน/ยิง Move+Strike เอง", Description = "กดปุ่มจริง = ฉีดปุ่มผ่าน TouchInput ของเกม (สำรอง keypress/mouse1click) เกมเล่นท่าและยิง Move เอง · ส่ง Remote = ยิงเอง", Options = { MODE_AUTO, MODE_INPUT, MODE_REMOTE }, Default = MODE_AUTO, Callback = function(c) cb.mode = MODE_MAP[c] or "auto" end })
    a:Dropdown({ Id = "af-walk", Name = "วิธีเดินเข้าหา", Options = { MOVE_AUTO, "stick", "stick2", "key", "push", "humanoid", "moveto", "control" }, Default = MOVE_AUTO,
        Callback = function(c) cb.moveMethod = (c == MOVE_AUTO) and "auto" or c MV.cur = cb.moveMethod ~= "auto" and cb.moveMethod or MV.cur X.key(nil) end })
    a:Dropdown({ Id = "af-part", Name = "ชิ้นส่วนเป้าหมาย (หมัด)", Options = COMBAT.parts, Default = cb.partName, Callback = function(c) cb.partName = c end })
    a:Toggle({ Id = "af-approach", Name = "เดินเข้าหาเมื่อไกล", Default = true, Callback = function(v) cb.approach = v == true end })
    a:Toggle({ Id = "af-face", Name = "หันกล้องเข้าเป้า", Default = true, Callback = function(v) cb.face = v == true end })
    a:Toggle({ Id = "af-stam", Name = "ประหยัดสตามินา (ไม่ออกท่าที่สตามินาไม่พอ)", Default = true, Callback = function(v) cb.saveStamina = v == true end })
    a:Toggle({ Id = "af-rest", Name = "สตามินาต่ำ → ถอยพักจนฟื้น (สวนอย่างเดียว)", Default = true, Callback = function(v) cb.restOn = v == true end })
    a:Toggle({ Id = "af-stamlock", Name = "ล็อกสตามินาฝั่ง client (ทดลอง)", Description = "ตั้ง Attribute Stamina = เต็มทุกเฟรม เฉพาะในเครื่องเรา ค่าจริงอยู่ที่ server ถ้า server เช็คเองท่าจะยังไม่ออกตอนหมดแรง", Default = false, Callback = function(v) cb.stamLock = v == true end })
    a:Toggle({ Id = "af-fm", Name = "เข้า FightMode ตอนเริ่ม", Default = true, Callback = function(v) cb.autoFightMode = v == true end })
    a:Toggle({ Id = "af-lock", Name = "กด T ล็อกเป้า (ยังไม่ทราบว่า T สลับหรือล็อกซ้ำ)", Default = false, Callback = function(v) cb.autoLock = v == true end })
    a:Toggle({ Id = "af-players", Name = "ตีผู้เล่น", Default = true, Callback = function(v) cb.players = v == true end })
    a:Toggle({ Id = "af-bots", Name = "ตีบอท/คู่ซ้อม (AIFighters, BoutBots, CareerTraining, ComparisonDummies)", Default = true, Callback = function(v) cb.bots = v == true end })
    a:Toggle({ Id = "af-hud", Name = "แสดงสถานะ + ตารางระยะบนจอ", Default = true, Callback = function(v) cb.hud = v == true setHud(cb.hud) end })

    local b = S("ปรับค่า AI (uncalibrated)", "Right")
    b:Slider({ Id = "af-push", Name = "ความเร็ววิธีเดิน push (stud/s)", Min = 4, Max = 20, Step = 1, Default = 10, Callback = function(v) cb.pushSpeed = tonumber(v) or 10 end })
    b:Slider({ Id = "af-bodyuntil", Name = "เปลี่ยนไปหาหัวเมื่อ StaminaMax เป้า ≤ (สัดส่วน)", Min = 0.1, Max = 1, Step = 0.05, Default = 0.55, Callback = function(v) cb.bodyUntil = tonumber(v) or 0.55 end })
    b:Slider({ Id = "af-snapfirst", Name = "แตะก้านคอสวนหมัดแรก (โอกาส)", Min = 0, Max = 1, Step = 0.05, Default = 0.35, Callback = function(v) cb.snapFirst = tonumber(v) or 0.35 end })
    b:Slider({ Id = "af-snapcombo", Name = "แตะก้านคอสวนหมัดที่ 2 ของ 1-2 (โอกาส)", Min = 0, Max = 1, Step = 0.05, Default = 0.85, Callback = function(v) cb.snapCombo = tonumber(v) or 0.85 end })
    b:Slider({ Id = "af-counterkick", Name = "หลบหมัดแล้วสวนด้วยก้านคอ (โอกาส)", Min = 0, Max = 1, Step = 0.05, Default = 0.6, Callback = function(v) cb.counterKick = tonumber(v) or 0.6 end })
    b:Slider({ Id = "af-combo", Name = "โอกาสเปิดคอมโบตอนบุก", Min = 0, Max = 1, Step = 0.05, Default = 0.45, Callback = function(v) cb.comboRate = tonumber(v) or 0.45 end })
    b:Slider({ Id = "af-kick", Name = "โอกาสเลือกเตะ (เมื่อหมัดก็ถึง)", Min = 0, Max = 1, Step = 0.05, Default = 0.4, Callback = function(v) cb.kickShare = tonumber(v) or 0.4 end })
    b:Slider({ Id = "af-highkick", Name = "สัดส่วนเตะสูง (หัว)", Min = 0, Max = 1, Step = 0.05, Default = 0.4, Callback = function(v) cb.highKick = tonumber(v) or 0.4 end })
    b:Slider({ Id = "af-bodykick", Name = "สัดส่วนเตะลำตัว (ที่เหลือ = เตะขา)", Min = 0, Max = 1, Step = 0.05, Default = 0.25, Callback = function(v) cb.bodyKick = tonumber(v) or 0.25 end })
    b:Slider({ Id = "af-bodypunch", Name = "โอกาสต่อยลำตัว (BodyShot)", Min = 0, Max = 1, Step = 0.05, Default = 0.2, Callback = function(v) cb.bodyPunch = tonumber(v) or 0.2 end })
    b:Slider({ Id = "af-lunge", Name = "ออกท่าเมื่อขาดระยะ ≤ สัดส่วนก้าวเข้า", Desc = "0 = ต้องถึงระยะแขน/ขาเป๊ะ 1 = ใช้ก้าวเข้าเต็ม", Description = "0 = ต้องถึงระยะแขน/ขาเป๊ะ · 1 = ใช้ก้าวเข้า (StepIn) เต็มที่", Min = 0, Max = 1, Step = 0.05, Default = 0.7, Callback = function(v) cb.lungeShare = tonumber(v) or 0.7 end })
    b:Slider({ Id = "af-close", Name = "ประชิด = ระยะ ≤ สัดส่วนของระยะแขน", Description = "ประชิดจะใช้ อัปเปอร์คัต/ฮุก/เข่า", Min = 0.2, Max = 1, Step = 0.05, Default = 0.55, Callback = function(v) cb.closeFrac = tonumber(v) or 0.55 end })
    b:Slider({ Id = "af-chase", Name = "รัศมีหาเป้า (stud)", Min = 6, Max = 120, Step = 1, Default = 40, Callback = function(v) cb.chase = tonumber(v) or 40 end })
    b:Slider({ Id = "af-blockgap", Name = "เผื่อระยะตอนตัดสินใจป้องกัน (stud)", Min = 0, Max = 8, Step = 0.5, Default = 3, Callback = function(v) cb.blockGap = tonumber(v) or 3 end })
    b:Slider({ Id = "af-sliplead", Name = "หลบก่อนท่าถึง (วินาที)", Min = 0, Max = 0.3, Step = 0.01, Default = 0.08, Callback = function(v) cb.slipLead = tonumber(v) or 0.08 end })
    b:Slider({ Id = "af-slipmin", Name = "เวลาน้อยสุดที่ยังหลบทัน (ไม่ทัน = กัน)", Min = 0, Max = 0.4, Step = 0.01, Default = 0.12, Callback = function(v) cb.slipMinWindup = tonumber(v) or 0.12 end })
    b:Slider({ Id = "af-grabevery", Name = "จับล็อกห่างกันอย่างน้อย (วินาที)", Min = 1, Max = 10, Step = 0.5, Default = 3.5, Callback = function(v) cb.grabEvery = tonumber(v) or 3.5 end })
    b:Slider({ Id = "af-restbelow", Name = "พักเมื่อสตามินาต่ำกว่า (สัดส่วน)", Min = 0.05, Max = 0.6, Step = 0.01, Default = 0.22, Callback = function(v) cb.restBelow = tonumber(v) or 0.22 end })
    b:Slider({ Id = "af-restuntil", Name = "กลับมาบุกเมื่อสตามินาถึง (สัดส่วน)", Min = 0.2, Max = 1, Step = 0.05, Default = 0.5, Callback = function(v) cb.restUntil = tonumber(v) or 0.5 end })
    b:Slider({ Id = "af-interval", Name = "พักหลังจบท่า (วินาที)", Min = 0.05, Max = 1.5, Step = 0.05, Default = 0.15, Callback = function(v) cb.interval = tonumber(v) or 0.15 end })
    b:Slider({ Id = "af-delayadj", Name = "ชดเชยหน่วง Move→Strike (โหมด Remote)", Min = -0.2, Max = 0.4, Step = 0.01, Default = 0, Callback = function(v) cb.delayAdj = tonumber(v) or 0 end })
    b:Slider({ Id = "af-speed", Name = "speed ใน Strike (โหมด Remote)", Description = "มัธยฐานใน log เก่า 17.7 (ช่วง 9.26-39.96)", Min = 8, Max = 40, Step = 0.1, Default = 17.7, Callback = function(v) cb.speed = tonumber(v) or 17.7 end })
    b:Slider({ Id = "af-quality", Name = "quality ใน Strike (โหมด Remote)", Description = "มัธยฐานใน log เก่า 0.79 (ช่วง 0.307-0.996)", Min = 0.3, Max = 1, Step = 0.01, Default = 0.79, Callback = function(v) cb.quality = tonumber(v) or 0.79 end })
    b:Button({ Name = "ดั้มความรู้ AI (ท่าทั้งหมด/ปุ่ม/สตามินา/ท่าที่ไม่รู้จัก/การเดิน)", Icon = "save", Callback = function()
        local ok, where = X.dumpAI()
        uiNotify(ok and "Success" or "Warning", "ดั้ม AI", ok and ("AI_Knowledge.txt → " .. tostring(where)) or tostring(where), 5)
    end })
    b:Button({ Name = "คัดลอกตารางระยะท่า ↔ เป้าใกล้สุด", Icon = "save", Callback = copyRange })
    b:Button({ Name = "คัดลอกความจำ AI (อัตราเข้า/คอมโบ/ท่าที่ศัตรูชอบ)", Icon = "save", Callback = function()
        local ok = copyText(X.memText())
        uiNotify(ok and "Success" or "Info", "ความจำ AI", ok and "คัดลอกแล้ว" or "executor ไม่มี setclipboard", 4)
    end })
    b:Button({ Name = "ล้างความจำ AI", Icon = "rotate-ccw", Callback = function()
        AF.mem = { moves = {}, opp = {}, combos = {}, trans = {}, walk = MV.works }
        X.memSave(true)
        uiNotify("Success", "ความจำ AI", "ล้างแล้ว", 3)
    end })

    local d = S("ดั้ม คลินช์ / พื้น / จับขา", "Right")
    d:Button({ Name = "ดั้มค่า Grapple/พื้น/จับขา ครบทุก key → Grapple_Dump.txt", Icon = "save", Callback = function()
        local ok, where = X.dumpGrapple()
        uiNotify(ok and "Success" or "Warning", "ดั้ม Grapple", tostring(where), 5)
    end })
    d:Toggle({ Id = "af-rec", Name = "บันทึกสถานะระหว่างสู้ (เปิดก่อนคลินช์/ล้ม/จับขา ปิดแล้วได้ GrappleLog.txt)", Default = false, Callback = function(v)
        if v == true then
            X.recStart()
            uiNotify("Info", "บันทึก", "เริ่มบันทึกแล้ว เข้าคลินช์/ล้ม/จับขา แล้วปิดสวิตช์", 4)
        else
            local ok, where = X.recStop()
            if ok ~= false or where ~= "ยังไม่ได้เปิด" then uiNotify(ok and "Success" or "Warning", "บันทึก", tostring(where), 5) end
        end
    end })
    b:Button({ Name = "คัดลอกรายชื่อข้อต่อ/ชิ้นส่วนตัวละคร (ดีบัก)", Icon = "save", Callback = IN.copyJoints })
end

-- UI: ใช้ AstraUI เดิมในแท็บ "ต่อสู้" (ผู้ใช้สั่งไม่ใช้ Prism ของ 2K)
buildFightControls(function(name, side) return T.fight:Section({ Name = name, Side = side or "Left", Icon = "shield-alert" }) end)

end

xpcall(function()

----------------------------------------------------------------
-- 5b) ต่อสู้ (ต่อ): FightMode / Stance / Slip / GetUp / Clinch / Takedown / Drive / Release / Shove / Single / Slam / ลงพื้น / Taunt / ตัวอ่านค่า
--  ที่มาของ args (ทุกบรรทัดตามได้):
--    PlayerScripts.FighterController (PlayerScripts_003.lua): Block/FightMode/Slip/GetUp/Stance/Grapple/Strike/Fell
--    PlayerScripts.EmoteClient       (PlayerScripts_003.lua): Emote("taunt", key) / Emote("stop")
--    Spy.txt: Move("Clinch"/"ClinchShot", Vector3, BasePart, เวลา) แล้วตาม Grapple("Clinch"/"Shot", Model, ความเร็วสัมพัทธ์) ห่าง 0.17-0.25 วินาที
--  ค่าคงที่ที่ซอร์สอ้างถึงแต่ไม่ได้ส่งมา (CombatConfig.*, Combat.Grapple) อ่านจากโมดูลของเกมตอนรัน ไม่ฮาร์ดโค้ด
--  ไม่ได้รันในเกมจริง: ทุกปุ่มด้านล่างยังไม่ผ่านการทดสอบ
----------------------------------------------------------------
local FA = {
    gap = { slip = 0.55, grab = 0.5 },         -- slip = CombatConfig.Slip.Time 0.55           -- uncalibrated: ระยะห่างขั้นต่ำระหว่างการส่ง (ฝั่งเรา)
    grabRange = 6,                               -- uncalibrated: ระยะที่ยอมกอด/ลงพื้น (stud) ซอร์สใช้ 5 กับ ground-enter
    delayClinch = 0.17, delayShot = 0.25,        -- จาก Spy.txt (23.36->23.53, 25.36->25.61) uncalibrated
    driveGap = 0.25,                             -- FighterController ส่ง drive ซ้ำห่างอย่างน้อย 0.25 วินาที
    lastSlip = 0, lastGrab = 0,
    driveOn = false, autoGetUp = false,
    status = "-",
    sent = { grapple = 0, slip = 0, getup = 0, stance = 0, fightmode = 0, emote = 0 },
    lastFightMode = nil,
}

-- ----- ตัวช่วยคณิตล้วน (เช็คได้โดยไม่ต้องเปิดเกม) -----
-- ทิศแนวราบจาก a ไปหา b เป็นเวกเตอร์หน่วย ถ้าใกล้กันเกินไปคืน nil (ตามซอร์ส: ขนาด <= 0.05 ถือว่าไม่มีทิศ)
local function flatUnit(a, b)
    local d = b - a
    local flat = Vector3.new(d.X, 0, d.Z)
    if flat.Magnitude <= 0.05 then return nil end
    return flat.Unit
end

-- ความเร็วสัมพัทธ์ที่ client ส่งใน Grapple(Grab, target, ค่านี้) สูตรจากซอร์ส (PostSimulation ใน FighterController)
local function approachSpeed(myPos, myVel, tPos, tVel)
    local u = flatUnit(myPos, tPos)
    if not u then return 0 end
    return (myVel - tVel):Dot(u)
end

-- ----- อ่านโมดูลของเกมตอนรัน (ไม่ฮาร์ดโค้ดตัวเลขที่ไม่มีในไฟล์ที่ส่งมา) -----
local gm = {}
local function gameModule(name)
    if gm[name] ~= nil then return gm[name] or nil end
    local f = ReplicatedStorage:FindFirstChild("Combat")
    local m = f and f:FindFirstChild(name)
    if not (m and m:IsA("ModuleScript")) then gm[name] = false return nil, "ไม่พบ Combat." .. name end
    local ok, res = pcall(require, m)
    if not ok or type(res) ~= "table" then gm[name] = false return nil, "require Combat." .. name .. " ไม่สำเร็จ: " .. tostring(res) end
    gm[name] = res
    return res
end

-- เดินตามคีย์ใน CombatConfig เช่น cfg("Grapple", "SlamHeight") คืน nil เมื่อไม่มีค่า (ไม่ใช่ 0)
local function cfg(...)
    local C = gameModule("CombatConfig")
    if not C then return nil end
    local v = C
    for _, k in ipairs({ ... }) do
        if type(v) ~= "table" then return nil end
        v = v[k]
    end
    return v
end

local function grappleFn(name, ...)
    local G = gameModule("Grapple")
    if not G or type(G[name]) ~= "function" then return nil end
    local ok, a, b = pcall(G[name], ...)
    if ok then return a, b end
    return nil
end

local function resolveFightRemotes()
    local f = ReplicatedStorage
    for _, seg in ipairs(COMBAT.remotesPath) do f = f and f:FindFirstChild(seg) end
    if not f then return false, "ไม่พบ ReplicatedStorage.Combat.Remotes" end
    for _, n in ipairs({ "Grapple", "Slip", "GetUp", "Stance", "FightMode", "Emote" }) do
        local r = f:FindFirstChild(n)
        CR[n] = (r and r:IsA("RemoteEvent")) and r or nil
    end
    return true
end

local function faReady(needRemote)
    local ok, err = ensureCombat()
    if not ok then return false, err end
    local ok2, err2 = resolveFightRemotes()
    if not ok2 then return false, err2 end
    if needRemote and not CR[needRemote] then return false, "ไม่พบ RemoteEvent " .. needRemote end
    local root, me = myRoot()
    if not root then return false, "ไม่มีตัวละคร" end
    return true, root, me
end

local function stateOf(model)
    if typeof(model) ~= "Instance" then return nil end
    local ok, s = pcall(function() return model:GetAttribute("FightState") end)
    if not ok then return nil end
    return s or "Active" -- ซอร์สใช้ (FightState or "Active")
end

local function pickWhere(origin, range, pred)
    local best, bestD
    for _, m in ipairs(candidateModels()) do
        local r = m:FindFirstChild("HumanoidRootPart")
        if r and r:IsA("BasePart") and validVec(r.Position) and pred(m, stateOf(m)) then
            local d = (r.Position - origin).Magnitude
            if d <= range and (not bestD or d < bestD) then best, bestD = m, d end
        end
    end
    return best, bestD
end

local function taunting(me)
    local f = cfg("taunting")
    if type(f) ~= "function" then return nil end -- ไม่ทราบ: ไม่ใช้เป็นเงื่อนไข
    local ok, r = pcall(f, me)
    if ok then return r ~= nil end
    return nil
end

-- ----- FightMode / Stance / Slip / GetUp -----
local function sendFightMode(on)
    local ok, root, me = faReady("FightMode")
    if not ok then return false, root end
    -- เงื่อนไขจากซอร์ส: ไม่ใช่ Workout / InBout / Tutorial / LeagueRef
    if stateOf(me) == "Workout" or me:GetAttribute("InBout") == true
        or player:GetAttribute("MatchState") == "Tutorial" or me:GetAttribute("LeagueRef") == true then
        return false, "สถานะตอนนี้ไม่อนุญาตให้สลับ FightMode (Workout/InBout/Tutorial/League)"
    end
    CR.FightMode:FireServer(on == true)
    FA.lastFightMode = on == true
    FA.sent.fightmode += 1
    return true
end

local function sendStance(southpaw)
    local ok, root, me = faReady("Stance")
    if not ok then return false, root end
    if stateOf(me) ~= "Active" then return false, "ต้องอยู่สถานะ Active (ตอนนี้ " .. tostring(stateOf(me)) .. ")" end
    if taunting(me) == true then return false, "กำลัง taunt อยู่" end
    if cb.busy then return false, "กำลังออกท่าอยู่" end
    pcall(function() me:SetAttribute("Southpaw", southpaw == true) end) -- ซอร์สตั้ง Attribute ฝั่งเราก่อนส่ง
    CR.Stance:FireServer(southpaw == true)
    FA.sent.stance += 1
    return true
end

local SLIP_DIRS = { "Back", "Duck", "Left", "Right" } -- ค่าทั้งสี่ตัวมาจากซอร์ส (p366)
local function sendSlip(dir)
    local ok, root, me = faReady("Slip")
    if not ok then return false, root end
    local valid = false
    for _, d in ipairs(SLIP_DIRS) do if d == dir then valid = true end end
    if not valid then return false, "ทิศ Slip ไม่ถูกต้อง" end
    if stateOf(me) ~= "Active" then return false, "ต้องอยู่สถานะ Active" end
    local now = os.clock()
    if now - FA.lastSlip < FA.gap.slip then return false, "ถี่เกินที่ตั้งไว้" end
    -- ซอร์สหัก stamina ก่อนส่ง (CombatConfig.Slip.Stamina) ถ้าอ่านค่าได้ก็ไม่ส่งเมื่อ stamina ไม่พอ
    local cost = cfg("Slip", "Stamina")
    local stam = me:GetAttribute("Stamina")
    if type(cost) == "number" and type(stam) == "number" and stam < cost then
        return false, ("stamina ไม่พอ (%.1f < %.1f)"):format(stam, cost)
    end
    FA.lastSlip = now
    CR.Slip:FireServer(dir, workspace:GetServerTimeNow())
    FA.sent.slip += 1
    return true
end

local function sendGetUp()
    local ok, root, me = faReady("GetUp")
    if not ok then return false, root end
    if stateOf(me) ~= "OpenGuard" then return false, "GetUp ใช้ได้เมื่อ FightState = OpenGuard (ตอนนี้ " .. tostring(stateOf(me)) .. ")" end
    CR.GetUp:FireServer()
    FA.sent.getup += 1
    return true
end

-- ----- กอด / ลงพื้น / drive / ปล่อย / ผลัก / single / slam -----
local GRAB = {
    Clinch = { move = "Clinch", part = "Head", grab = "Clinch" },        -- Spy.txt 23.36 -> 23.53
    Takedown = { move = "ClinchShot", part = "LowerTorso", grab = "Shot" }, -- Spy.txt 25.36 -> 25.61 (ClinchOnly: ใช้ในคลินช์)
    Shot = { move = "Shot", part = "LowerTorso", grab = "Shot" },            -- v7: ช็อตจากท่ายืน (CombatConfig.Moves.Shot)
}

local function grabCycle(kind)
    local def = GRAB[kind]
    if not def then return false, "kind ไม่ถูกต้อง" end
    if cb.busy then return false, "กำลังออกท่าอยู่" end
    local ok, root, me = faReady("Grapple")
    if not ok then return false, root end
    if stateOf(me) ~= "Active" then return false, "ต้องอยู่สถานะ Active (ตอนนี้ " .. tostring(stateOf(me)) .. ")" end
    if os.clock() - FA.lastGrab < FA.gap.grab then return false, "ถี่เกินที่ตั้งไว้" end
    local tgt = pickWhere(root.Position, FA.grabRange, function(_, st) return not (st and COMBAT.deadStates[st]) end)
    if not tgt then return false, "ไม่มีเป้าในระยะ " .. FA.grabRange end
    local part = tgt:FindFirstChild(def.part)
    if not (part and part:IsA("BasePart") and validVec(part.Position)) then return false, "ไม่พบ " .. def.part .. " บนเป้า" end
    cb.busy = true
    FA.lastGrab = os.clock()
    local pass, e = pcall(function()
        if cb.blocking then fireBlock(false) end
        local point = pullToward(part.Position, root.Position, 0.5)
        CR.Move:FireServer(def.move, point, part, workspace:GetServerTimeNow())
        cb.sent.move += 1
        task.wait(kind == "Clinch" and FA.delayClinch or FA.delayShot)
        local r2 = myRoot()
        local tr = tgt:FindFirstChild("HumanoidRootPart")
        if not (alive and r2 and tr and tgt.Parent) then error("เป้าหลุดก่อนส่ง Grapple") end
        local rel = approachSpeed(r2.Position, r2.AssemblyLinearVelocity, tr.Position, tr.AssemblyLinearVelocity)
        CR.Grapple:FireServer(def.grab, tgt, rel)
        FA.sent.grapple += 1
        FA.status = ("%s -> %s (rel %.2f)"):format(def.grab, tgt.Name, rel)
    end)
    cb.busy = false
    if not pass then return false, tostring(e) end
    return true
end

-- drive: ส่งเวกเตอร์หน่วยแนวราบไปทางเป้า (ตามซอร์ส) และส่ง Vector3(0,0,0) เมื่อหยุด
local function driveTick(force)
    local ok, root, me = faReady("Grapple")
    if not ok then return false, root end
    if stateOf(me) ~= "Active" then return false, "ต้อง Active" end
    local tgt = pickWhere(root.Position, FA.grabRange + 4, function(_, st) return not (st and COMBAT.deadStates[st]) end)
    local tr = tgt and tgt:FindFirstChild("HumanoidRootPart")
    if not tr then return false, "ไม่มีเป้า" end
    local u = flatUnit(root.Position, tr.Position)
    if not u then return false, "เป้าทับตัวเรา" end
    CR.Grapple:FireServer("drive", u)
    FA.sent.grapple += 1
    return true
end

local function stopDrive()
    FA.driveOn = false
    if CR.Grapple then pcall(function() CR.Grapple:FireServer("drive", Vector3.new(0, 0, 0)) end) end
end

local function sendRelease()
    local ok, root, me = faReady("Grapple")
    if not ok then return false, root end
    local holding = grappleFn("holding", me)
    if not holding then return false, "ไม่ได้จับใครอยู่ (Combat.Grapple.holding ว่าง หรืออ่านโมดูลไม่ได้)" end
    if grappleFn("takedown", me) then return false, "อยู่ระหว่าง takedown" end
    local drop = grappleFn("drop", me)
    if typeof(drop) ~= "Vector3" then return false, "Combat.Grapple.drop ไม่คืน Vector3" end
    CR.Grapple:FireServer("release", drop)
    FA.sent.grapple += 1
    return true
end

local function sendShove()
    local ok, root, me = faReady("Grapple")
    if not ok then return false, root end
    local holder = grappleFn("heldBy", me)
    if not holder then return false, "ไม่มีใครจับเราอยู่ (shove ใช้สวนตอนโดนจับ)" end
    local foot = cfg("Grapple", "ShoveFooting")
    local raised = grappleFn("raised", holder, me)
    if type(foot) ~= "number" or type(raised) ~= "number" then return false, "อ่าน ShoveFooting/raised ไม่ได้" end
    if raised > foot then return false, "เท้าเราลอยเกินกว่าจะ shove" end
    CR.Grapple:FireServer("shove", workspace:GetServerTimeNow())
    FA.sent.grapple += 1
    return true
end

local function sendSingle()
    local ok, root, me = faReady("Grapple")
    if not ok then return false, root end
    local _, kind = grappleFn("holding", me)
    if kind ~= "Kick" then return false, "ต้องจับขาที่เตะอยู่ (holding kind = Kick)" end
    if cfg("Grapple", "SingleLeg", "On") ~= true then return false, "CombatConfig.Grapple.SingleLeg.On ไม่ใช่ true" end
    CR.Grapple:FireServer("single")
    FA.sent.grapple += 1
    return true
end

local function sendSlam()
    local ok, root, me = faReady("Grapple")
    if not ok then return false, root end
    local held = grappleFn("holding", me)
    if not held then return false, "ไม่ได้จับใครอยู่" end
    local height = cfg("Grapple", "SlamHeight")
    local raised = grappleFn("raised", me, held)
    if not grappleFn("lifting", me) then return false, "ยังไม่ได้ยกเป้า (ต้องยกมือก่อน)" end
    if type(height) ~= "number" or type(raised) ~= "number" or raised < height then return false, "ยกยังไม่สูงพอ" end
    CR.Grapple:FireServer("slam")
    FA.sent.grapple += 1
    return true
end

local GROUND_OK = { OpenGuard = true, Shelled = true, Down = true, Turtle = true } -- ตามซอร์ส
local function sendGroundEnter()
    local ok, root, me = faReady("Grapple")
    if not ok then return false, root end
    local tgt = pickWhere(root.Position, 5, function(_, st) return GROUND_OK[st] == true end)
    if not tgt then return false, "ไม่มีเป้าที่ล้ม/OpenGuard/Turtle ในระยะ 5 stud" end
    local tr = tgt:FindFirstChild("HumanoidRootPart")
    local flat = tr and (tr.Position - root.Position) * Vector3.new(1, 0, 1)
    if not flat or flat.Magnitude >= 5 then return false, "เป้าไกลเกิน 5 stud (แนวราบ)" end
    CR.Grapple:FireServer("ground", "enter", tgt)
    FA.sent.grapple += 1
    return true
end

-- ----- Taunt (Emote) คีย์อ่านจาก Combat.Emotes ของเกมตอนรัน -----
local function tauntKeys()
    local E = gameModule("Emotes")
    if not E or type(E.of) ~= "function" or type(E.get) ~= "function" then return {} end
    local ok, set = pcall(E.of, player)
    local out = {}
    if ok and type(set) == "table" and type(set.Taunt) == "table" then
        for key, id in pairs(set.Taunt) do
            local okg, def = pcall(E.get, id)
            if okg and def ~= nil then out[#out + 1] = key end
        end
    end
    table.sort(out, function(a, b) return tostring(a) < tostring(b) end)
    return out
end

local function sendTaunt(key)
    local ok, root, me = faReady("Emote")
    if not ok then return false, root end
    if stateOf(me) ~= "Active" or me:GetAttribute("MatchHold") == true or me:GetAttribute("Emote") ~= nil then
        return false, "ตอนนี้ taunt ไม่ได้ (ต้อง Active, ไม่ MatchHold, ไม่มี Emote ค้าง)"
    end
    CR.Emote:FireServer("taunt", key)
    FA.sent.emote += 1
    return true
end

local function sendEmoteStop()
    local ok, err = faReady("Emote")
    if not ok then return false, err end
    CR.Emote:FireServer("stop")
    FA.sent.emote += 1
    return true
end

-- ----- ตัวอ่านค่า (อ่านอย่างเดียว) -----
-- Attribute เหล่านี้ server เป็นผู้ตั้ง ฝั่ง client เขียนทับแล้วไม่ถูกส่งกลับไปที่ server จึงไม่มีโหมด "ล็อกค่า"
local function readout(model)
    if typeof(model) ~= "Instance" then return "-" end
    local function g(n) local ok, v = pcall(function() return model:GetAttribute(n) end) return ok and v or nil end
    local function num(v) return type(v) == "number" and ("%.1f"):format(v) or "?" end
    return ("%s | Stamina %s/%s | Head %s | Rocked %s"):format(tostring(g("FightState") or "Active"),
        num(g("Stamina")), num(g("StaminaMax") or cfg("MaxStamina")), num(g("Head")), num(g("Rocked")))
end

-- ส่งฟังก์ชันให้ AI ในบล็อกออโต้ต่อสู้ใช้ (หลบ / จับล็อก / ผลักหนี / ลงพื้น)
cb.api.slip = sendSlip
cb.api.grab = grabCycle
cb.api.shove = sendShove
cb.api.heldBy = function(me) return grappleFn("heldBy", me) end
cb.api.ground = sendGroundEnter
cb.api.grabRange = function() return FA.grabRange end
cb.api.holding = function(me) return grappleFn("holding", me) end
cb.api.single = sendSingle

-- ----- UI -----
local secMode = T.fight:Section({ Name = "โหมด / ท่าทาง", Side = "Left", Icon = "shield-alert" })
local function reportResult(title, ok, err)
    if ok then FA.status = title .. " ส่งแล้ว" else FA.status = title .. ": " .. tostring(err) end
    notify(ok and "Success" or "Warning", "ต่อสู้", FA.status, 3)
end

local _, me0 = myRoot()
FA.ui = { fightmode = true, southpaw = (me0 and me0:GetAttribute("Southpaw") == true) or false } -- ซอร์ส: ตัวแปร fight mode เริ่มที่ true
secMode:Toggle({ Id = "fa-fightmode", Name = "FightMode", Description = "FightMode:FireServer(bool) ตามซอร์ส (ค่าเริ่มต้นฝั่ง client ในซอร์สคือเปิด) ใช้ไม่ได้ตอน Workout/InBout/Tutorial/League", Default = FA.ui.fightmode,
    Callback = function(v)
        v = v == true
        if v == FA.ui.fightmode then return end
        local ok, err = sendFightMode(v)
        if ok then FA.ui.fightmode = v end
        reportResult("FightMode", ok, err)
    end })
secMode:Toggle({ Id = "fa-southpaw", Name = "Southpaw (กลับข้าง)", Description = "ตั้ง Attribute Southpaw แล้วส่ง Stance(bool) ต้อง Active และไม่ taunt", Default = FA.ui.southpaw,
    Callback = function(v)
        v = v == true
        if v == FA.ui.southpaw then return end
        local ok, err = sendStance(v)
        if ok then FA.ui.southpaw = v end
        reportResult("Stance", ok, err)
    end })
secMode:Button({ Name = "GetUp (เมื่อ OpenGuard)", Icon = "navigation", Callback = function() reportResult("GetUp", sendGetUp()) end })
secMode:Toggle({ Id = "fa-autogetup", Name = "Auto GetUp", Description = "ส่ง GetUp ทุกครั้งที่ FightState เป็น OpenGuard (ห่างกัน 1 วินาที)", Default = false,
    Callback = function(v) FA.autoGetUp = v == true end })

local secSlip = T.fight:Section({ Name = "Slip", Side = "Left", Icon = "activity" })
for _, d in ipairs(SLIP_DIRS) do
    secSlip:Button({ Name = "Slip " .. d, Icon = "activity", Callback = function() reportResult("Slip " .. d, sendSlip(d)) end })
end
secSlip:Slider({ Id = "fa-slipgap", Name = "ห่างกันกี่วินาที · uncalibrated", Min = 0.2, Max = 2, Step = 0.05, Default = 0.55, Callback = function(v) FA.gap.slip = tonumber(v) or 0.55 end })

local secGrab = T.fight:Section({ Name = "กอด / ลงพื้น", Side = "Right", Icon = "navigation" })
secGrab:Button({ Name = "Clinch เป้าใกล้สุด", Icon = "navigation", Callback = function() task.spawn(function() reportResult("Clinch", grabCycle("Clinch")) end) end })
secGrab:Button({ Name = "Shot (ช็อตจากท่ายืน) เป้าใกล้สุด", Icon = "navigation", Callback = function() task.spawn(function() reportResult("Shot", grabCycle("Shot")) end) end })
secGrab:Button({ Name = "Takedown (ClinchShot ในคลินช์) เป้าใกล้สุด", Icon = "navigation", Callback = function() task.spawn(function() reportResult("Takedown", grabCycle("Takedown")) end) end })
secGrab:Toggle({ Id = "fa-drive", Name = "Drive ไปทางเป้า", Description = "ส่ง Grapple(\"drive\", ทิศ) ซ้ำทุก 0.25 วินาที และส่งศูนย์เมื่อปิด", Default = false,
    Callback = function(v)
        if v == true then
            local ok, err = faReady("Grapple")
            if not ok then
                FA.driveOn = false
                notify("Warning", "ต่อสู้", tostring(err), 4)
                return
            end
            FA.driveOn = true
        else
            stopDrive()
        end
    end })
secGrab:Button({ Name = "Release (ปล่อยคนที่จับ)", Icon = "navigation", Callback = function() reportResult("Release", sendRelease()) end })
secGrab:Button({ Name = "Shove (สวนตอนโดนจับ)", Icon = "navigation", Callback = function() reportResult("Shove", sendShove()) end })
secGrab:Button({ Name = "Single leg", Icon = "navigation", Callback = function() reportResult("Single", sendSingle()) end })
secGrab:Button({ Name = "Slam (หลังยกเป้าเอง)", Icon = "navigation", Callback = function() reportResult("Slam", sendSlam()) end })
secGrab:Button({ Name = "ลงพื้นหาเป้าที่ล้ม (ground enter)", Icon = "navigation", Callback = function() reportResult("Ground", sendGroundEnter()) end })
secGrab:Slider({ Id = "fa-grabrange", Name = "ระยะกอด (stud) · uncalibrated", Min = 2, Max = 12, Step = 0.5, Default = 6, Callback = function(v) FA.grabRange = tonumber(v) or 6 end })
secGrab:Slider({ Id = "fa-grabgap", Name = "ห่างกันกี่วินาทีต่อการกอด · uncalibrated", Min = 0.2, Max = 3, Step = 0.05, Default = 0.5, Callback = function(v) FA.gap.grab = tonumber(v) or 0.5 end })

local secTaunt = T.fight:Section({ Name = "Taunt / Emote", Side = "Right", Icon = "sparkles" })
FA.tauntIdx = 0
secTaunt:Button({ Name = "Taunt ช่องถัดไป (วนตามที่ตั้งไว้)", Icon = "sparkles",
    Callback = function()
        local keys = tauntKeys()
        if #keys == 0 then return notify("Warning", "ต่อสู้", "อ่านรายการ Taunt จาก Combat.Emotes ไม่ได้ หรือยังไม่ได้ตั้งไว้", 4) end
        FA.tauntIdx = (FA.tauntIdx % #keys) + 1
        local key = keys[FA.tauntIdx]
        reportResult("Taunt " .. tostring(key), sendTaunt(key))
    end })
secTaunt:Button({ Name = "หยุด Emote", Icon = "sparkles", Callback = function() reportResult("Emote stop", sendEmoteStop()) end })

local secRead = T.fight:Section({ Name = "ค่าสถานะ (อ่านอย่างเดียว)", Side = "Right", Icon = "activity" })
local readMe = secRead:Paragraph({ Title = "ตัวเรา", Content = "-" })
local readTgt = secRead:Paragraph({ Title = "เป้าใกล้สุด", Content = "-" })
local readFa = secRead:Paragraph({ Title = "ส่งไปแล้ว", Content = "-" })

task.spawn(function()
    local lastDrive, lastGetUp = 0, 0
    while alive and not window._destroyed do
        local now = os.clock()
        if FA.driveOn and now - lastDrive >= FA.driveGap then
            lastDrive = now
            local ok, err = driveTick()
            if not ok then FA.status = "drive: " .. tostring(err) end
        end
        if FA.autoGetUp and now - lastGetUp >= 1 then
            local _, me = myRoot()
            if me and stateOf(me) == "OpenGuard" then
                lastGetUp = now
                pcall(sendGetUp)
            end
        end
        task.wait(0.05)
    end
end)

task.spawn(function()
    while alive and not window._destroyed do
        local root, me = myRoot()
        pcall(function()
            readMe:SetContent(me and readout(me) or "ไม่มีตัวละคร")
            local tgt = root and pickWhere(root.Position, 30, function() return true end)
            readTgt:SetContent(tgt and (tgt.Name .. " | " .. readout(tgt)) or "ไม่มีในระยะ 30")
            readFa:SetContent(("%s\ngrapple %d slip %d getup %d stance %d fightmode %d emote %d"):format(
                FA.status, FA.sent.grapple, FA.sent.slip, FA.sent.getup, FA.sent.stance, FA.sent.fightmode, FA.sent.emote))
        end)
        task.wait(0.5)
    end
end)

-- Auto Strike: บีบ speed ให้อยู่ในช่วง CombatConfig.MinImpactSpeed..MaxImpactSpeed ที่ซอร์สใช้ (อ่านตอนรัน ถ้าอ่านไม่ได้ก็ไม่บีบ)
cb.clampSpeed = function(s)
    local lo, hi = cfg("MinImpactSpeed"), cfg("MaxImpactSpeed")
    if type(lo) == "number" and s < lo then s = lo end
    if type(hi) == "number" and s > hi then s = hi end
    return s
end

do
    local prevShutdown = combatShutdown
    combatShutdown = function()
        FA.driveOn, FA.autoGetUp = false, false
        pcall(stopDrive)
        pcall(prevShutdown)
    end
end

end, function(e) pcall(notify, "Error", "ต่อสู้", "บล็อกต่อสู้ใหม่ล้มเหลว: " .. tostring(e), 8) end)

-- ===== Replay / Macro (ใช้กับ remote ที่ยังไม่รู้ความหมาย args) =====
local replay = { on = false, sub = "", from = "", to = "", fixTime = true, interval = 2, count = 0, last = "-" }

local function pickRecorded(sub)
    sub = trim(sub):lower()
    if sub == "" then return nil end
    local exact, partial
    for _, path in ipairs(rec.order) do
        local lp = path:lower()
        if lp:match("([^%.]+)$") == sub then exact = exact or path end
        if not partial and lp:find(sub, 1, true) then partial = path end
    end
    local path = exact or partial
    return path and rec.last[path] or nil, path
end

-- args ที่จำไว้ + แทนที่สตริงตรงตัว + ขยับค่าที่หน้าตาเป็นเวลา server (ค่ามากกว่า 1e9 และห่างจากเวลาตอนจับไม่เกิน 5 วินาที) ให้เป็นปัจจุบัน
local function rebuildArgs(e, from, to, fixTime)
    local out = { n = e.args.n }
    local nowSrv = workspace:GetServerTimeNow()
    for i = 1, e.args.n do
        local v = e.args[i]
        if type(v) == "string" and from ~= "" and v == from then
            v = to
        elseif fixTime and type(v) == "number" and v > 1e9 and math.abs(v - e.srv) < 5 then
            v = nowSrv + (v - e.srv)
        end
        out[i] = v
    end
    return out
end

local function replayOnce()
    local e, path = pickRecorded(replay.sub)
    if not e then return false, "ยังไม่เคยจับ remote ชื่อนี้ ทำการกระทำในเกมมือ 1 ครั้งก่อน" end
    local r = e.remote
    if not (r and r.Parent) then return false, "remote ถูกลบแล้ว: " .. tostring(path) end
    local a = rebuildArgs(e, replay.from, replay.to, replay.fixTime)
    if e.cls == "RemoteFunction" then
        local ok, res = pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
        replay.count += 1
        replay.last = ok and ("Invoke ได้ค่า " .. sline(res, 3, {})) or ("Invoke error " .. tostring(res))
        return ok, replay.last
    end
    local ok, err = pcall(function() r:FireServer(table.unpack(a, 1, a.n)) end)
    replay.count += 1
    replay.last = ok and ("Fire " .. tostring(path)) or ("Fire error " .. tostring(err))
    return ok, replay.last
end

local function recordedText()
    local out = { "# remote ที่จับขาออกได้ตั้งแต่โหลดสคริปต์  (เวลา " .. os.date("%Y-%m-%d %H:%M:%S") .. ")" }
    for _, path in ipairs(rec.order) do
        local e = rec.last[path]
        local parts = {}
        for i = 1, e.args.n do
            local ok, s = pcall(sline, e.args[i], 3, {})
            parts[i] = ok and s or "<?>"
        end
        out[#out + 1] = ("%5d  %-22s %s(%s)"):format(e.n, e.cls, path, table.concat(parts, ", "))
    end
    return table.concat(out, "\n")
end

local secRep = T.replay:Section({ Name = "ยิงซ้ำการเรียกที่จับได้", Side = "Left", Icon = "rotate-ccw" })
secRep:Paragraph({
    Title = "วิธีใช้",
    Content = "1) ทำการกระทำในเกมมือ 1 ครั้ง (เช่น ซ้อม 1 รอบ, แลกโค้ด, กดรับ Playtime) สคริปต์จะจำ args ล่าสุดของ remote ทุกตัวอัตโนมัติ ไม่ต้องเปิด Spy\n2) พิมพ์ชื่อ remote ด้านล่าง เช่น Workout, Claim\n3) กด Replay 1 ครั้ง หรือเปิด Loop\nนี่ไม่รู้ความหมาย args มันแค่ส่งซ้ำของจริงที่เกมส่งเอง ผลที่เซิร์ฟเวอร์ยอมรับยังไม่ยืนยัน",
})
secRep:Input({ Id = "rep-sub", Name = "ชื่อ remote (ส่วนของเส้นทาง)", Placeholder = "เช่น Workout", Default = "", Callback = function(v) replay.sub = tostring(v or "") end })
secRep:Input({ Id = "rep-from", Name = "แทนที่สตริง: จาก (ไม่บังคับ)", Description = "เช่น โค้ดที่แลกไปมือ", Placeholder = "ALOHA", Default = "", Callback = function(v) replay.from = tostring(v or "") end })
secRep:Input({ Id = "rep-to", Name = "แทนที่สตริง: เป็น", Placeholder = "THANKFUL", Default = "", Callback = function(v) replay.to = tostring(v or "") end })
secRep:Toggle({ Id = "rep-fixtime", Name = "ปรับค่าเวลา server ให้เป็นปัจจุบัน", Description = "ขยับเฉพาะตัวเลข > 1e9 ที่ห่างจากเวลาตอนจับไม่เกิน 5 วินาที (เดาจากหน้าตาค่า)", Default = true, Callback = function(v) replay.fixTime = v == true end })
secRep:Button({
    Name = "Replay 1 ครั้ง", Icon = "zap",
    Callback = function()
        task.spawn(function()
            local ok, msg = replayOnce()
            notify(ok and "Success" or "Error", "Replay", tostring(msg), 4)
        end)
    end,
})
local secRep2 = T.replay:Section({ Name = "Loop / รายการ", Side = "Right", Icon = "save" })
secRep2:Slider({ Id = "rep-interval", Name = "ห่างกันกี่วินาที", Min = 0.2, Max = 30, Step = 0.1, Default = 2, Callback = function(v) replay.interval = tonumber(v) or 2 end })
secRep2:Toggle({
    Id = "rep-loop", Name = "Loop ยิงซ้ำ", Description = "หยุดเองเมื่อ error 3 ครั้งติดกัน", Default = false,
    Callback = function(v)
        replay.on = v == true
        if not replay.on then return end
        task.spawn(function()
            local bad = 0
            while replay.on and alive and not window._destroyed do
                local ok, msg = replayOnce()
                if ok then bad = 0 else bad += 1 end
                if bad >= 3 then
                    replay.on = false
                    notify("Error", "Replay", "หยุด Loop: " .. tostring(msg), 5)
                    break
                end
                task.wait(math.max(0.2, replay.interval))
            end
        end)
    end,
})
secRep2:Button({
    Name = "เซฟรายการ remote ที่จำไว้ (Recorded.txt)", Icon = "save",
    Callback = function()
        if #rec.order == 0 then return notify("Warning", "Replay", "ยังไม่มีการเรียกขาออกที่จับได้ (ต้องมี hookmetamethod)", 4) end
        local ok, msg = writeOut("Recorded.txt", recordedText())
        notify(ok and "Success" or "Error", "Replay", ok and ("เซฟแล้ว " .. msg) or tostring(msg), 4)
    end,
})
local repProg = secRep2:Paragraph({ Title = "สถานะ", Content = "ยังไม่ได้ยิง" })

-- ===== หมวด "ยังทำไม่ได้": การ์ดสถานะ + สิ่งที่ขาด =====
-- remotes = ชื่อ remote ที่เกี่ยวข้อง (ใช้เช็คว่า Spy เคยเห็นแล้วหรือยัง) ข้อมูลที่ขาดเขียนตามที่เห็นจริงในไฟล์ที่ส่งมาเท่านั้น
local pendingCards = {}
local function pending(tab, title, icon, missing, remotes)
    local card = tab:Card({ Title = title, Value = "ยังทำไม่ได้", Description = missing, Accent = "None", Icon = icon })
    pendingCards[#pendingCards + 1] = { card = card, remotes = remotes or {}, missing = missing }
end

pending(T.fight, "กอดขั้นสูง (backtake / reartake / lockstep / hooks / pummel / lift)", "navigation",
    "args ของคำสั่งพวกนี้อยู่ในซอร์ส FighterController แต่ส่งตามสถานะภายในของโมดูล Combat.Grapple (startLock, lockRound, rearTake ฯลฯ) ซึ่งอยู่ใน CombatModules_001.lua ที่ยังไม่ได้ส่งมา ต้องการ: CombatModules_001.lua (Grapple, Ground, CombatConfig, FightRules, Emotes, FighterAnim)",
    {})
pending(T.train, "ฝึกอัตโนมัติ (Workout)", "trophy",
    "ยังไม่มี log ตอนซ้อม ทำมือ 1 รอบแล้วใช้แท็บ Replay / Macro ยิงซ้ำ Workout หรือ Training ได้ (ความหมาย args ยังไม่รู้) ต้องการเพื่อทำให้ครบ: log 1 รอบ + ซอร์ส PlayerScripts ที่เรียก remote นี้",
    { "Workout", "Training" })
pending(T.train, "Career / Coach / Staff", "briefcase",
    "CareerRemotes.Call เป็น RemoteFunction ยังไม่รู้ชื่อคำสั่งที่ส่งเข้าไป ต้องการ: log ตอนกดเมนู Career + ซอร์ส Career, Coach, Staff",
    { "CareerRemotes", "Call" })
pending(T.train, "เป้า / กระสอบ / ยิม", "activity",
    "ยังไม่มีข้อมูล HeavyBagClient, GymClient ต้องการ: ซอร์สสองตัวนี้ + log ตอนต่อยกระสอบ",
    {})

pending(T.match, "เข้าแมตช์ / ยอมแพ้ / โหวต", "navigation",
    "ยังไม่มี log ของ Match.Request, Bout.Vote, Bout.Skip ต้องการ: log ตอนเริ่ม/จบแมตช์ + ซอร์ส BoutClient, Referee, MatchConfig",
    { "Match", "Bout" })
pending(T.match, "บอท / AIStyle", "shield-alert",
    "ยังไม่มี log ของ Bout.Bot, Remotes.AIStyle ต้องการ: log ตอนเริ่มสปาร์กับบอท + ซอร์ส Sparring",
    { "Bot", "AIStyle", "AIStruck" })
pending(T.match, "Ranked / League", "trophy",
    "ยังไม่มี log ของ Ranked, LeagueRemote, LeagueCall ต้องการ: log ตอนเปิดหน้า Ranked/League + ซอร์ส Ranked, League",
    { "League", "Record" })

pending(T.shop, "แลกโค้ด", "shopping-bag",
    "ยังไม่รู้ remote ที่ใช้แลกโค้ดและรูปแบบ args (ในไฟล์ spy ไม่มี) แต่รายชื่อโค้ดอยู่ในโมดูล Combat.Codes แลกมือ 1 โค้ดแล้วใช้แท็บ Replay พร้อม \"แทนที่สตริง\" เปลี่ยนเป็นโค้ดอื่นได้",
    { "Codes" })
pending(T.shop, "สปิน Perk / ร้านค้า / Pass", "sparkles",
    "Perks.Request, Store.Request, Pass.Request เป็น RemoteFunction ยังไม่เห็นชื่อคำสั่ง ต้องการ: log ตอนสปิน/เปิดร้าน/รับรางวัล Pass + ซอร์ส PerkRolls, StoreConfig, PassConfig",
    { "Perks", "Store", "Pass", "ShopRemotes", "Claim" })
pending(T.shop, "รับรางวัล Playtime / Daily", "trophy",
    "มี PlaytimeRemotes.Claim แต่ยังไม่เห็น args ต้องการ: log ตอนกดรับ 1 ครั้ง",
    { "Claim", "Earned" })

local secNoInfo = T.fight:Section({ Name = "อ่านก่อน", Side = "Right", Icon = "shield-alert" })
secNoInfo:Paragraph({
    Title = "ที่ทำไม่ได้ในแท็บนี้ และเหตุผล",
    Content = "1) ล็อก HP/Stamina: ค่า Stamina, StaminaMax, Head, Rocked เป็น Attribute ที่ server ตั้ง ฝั่ง client เขียนทับไม่ถูกส่งกลับ จึงทำได้แค่อ่าน (ส่วน ค่าสถานะ)\n2) Fell: ซอร์สส่งเองจากฟิสิกส์ฝั่ง client ตอนเกมเห็นว่าล้ม ไม่ใช่การกระทำที่กดได้ จึงไม่ทำปุ่มปลอมรายงาน\n3) Escape / Takedown / Grab (remote): ไม่มีสคริปต์ใดใน PlayerScripts ที่ 113 ตัวเรียกสามตัวนี้เลย จึงไม่มี args ให้ยึด ใช้ Clinch / Takedown (ClinchShot) / Release ที่ทำให้แล้วแทน\n4) backtake / reartake / lockstep / hooks / pummel / lift: รอ CombatModules_001.lua"
})
secNoInfo:Paragraph({
    Title = "ตรวจก่อนใช้ในเกม",
    Content = "ทุกปุ่มเขียนจากซอร์สและ Spy.txt แต่ยังไม่เคยรันในเกม ให้เปิดแท็บ Remote Spy ไว้ กดทีละปุ่มแล้วดูว่า server ตอบ (Struck / HitFx / Grapple ขาเข้า) หรือเงียบ ตัวเลข uncalibrated ปรับที่สไลเดอร์"
})

-- ===== Preferences =====
local secKeys = T.prefs:Section({ Name = "ปุ่มควบคุม", Side = "Left", Icon = "settings" })
secKeys:Keybind({ Id = "toggle-ui-key", Name = "ปุ่มเปิด/ปิดหน้าต่าง", Default = Enum.KeyCode.RightShift, Callback = function(k) if k then pcall(function() window:SetToggleKey(k) end) end end })

local SETTINGS_FILE = (probeFs() == "flat" and "TripleX_" or (FOLDER .. "/")) .. "CG_" .. tostring(game.PlaceId) .. "_" .. tostring(player.UserId) .. ".json"
local secSave = T.prefs:Section({ Name = "บันทึก / โหลด", Side = "Left", Icon = "save" })
secSave:Button({
    Name = "บันทึกการตั้งค่า", Icon = "save",
    Callback = function()
        local ok, err = pcall(function()
            if probeFs() == "none" then error("executor เขียนไฟล์ไม่ได้") end
            writefile(SETTINGS_FILE, HttpService:JSONEncode(window:GetState()))
        end)
        notify(ok and "Success" or "Error", "บันทึก", ok and "บันทึกแล้ว" or tostring(err), 3)
    end,
})
secSave:Button({
    Name = "โหลดการตั้งค่า", Icon = "rotate-ccw",
    Callback = function()
        local ok, err = pcall(function()
            if typeof(isfile) ~= "function" or not isfile(SETTINGS_FILE) then error("ยังไม่มีไฟล์ที่บันทึกไว้") end
            local decoded = HttpService:JSONDecode(readfile(SETTINGS_FILE))
            window:SetState(decoded)
        end)
        notify(ok and "Success" or "Error", "โหลด", ok and "โหลดแล้ว" or tostring(err), 3)
    end,
})

----------------------------------------------------------------
-- Unload
----------------------------------------------------------------
local function unload()
    if not alive then return end
    alive = false
    spy.on = false
    replay.on = false
    srcOpt.running = false
    pcall(combatShutdown)
    env.__TripleXCG_out = nil
    afk.on = false
    pcall(fxRestore)
    pcall(postApply, false)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, fn in ipairs(cleanups) do pcall(fn) end
    if floatGui then pcall(function() floatGui:Destroy() end) end
    pcall(function() window:Destroy() end)
end
env.__TripleXCG = unload

local secUn = T.prefs:Section({ Name = "สคริปต์", Side = "Right", Icon = "shield-alert" })
secUn:Button({ Name = "ปิดสคริปต์ (Unload)", Icon = "rotate-ccw", Callback = unload })

----------------------------------------------------------------
-- ลูปหลัก
----------------------------------------------------------------
task.spawn(function()
    local lastFx = 0
    while alive and not window._destroyed do
        if fx.on and os.clock() - lastFx > 3 then
            lastFx = os.clock()
            fxSweep()
        end
        if spy.on and spy.autosave and #spy.buf > 0 and os.clock() - spy.lastSave > 10 then
            spy.lastSave = os.clock()
            writeOut("Spy.txt", spyText())
        end
        pcall(function() cardSpy:SetValue(spy.on and ("เปิด · " .. #spy.buf .. " / ดัก " .. spy.watchedCount) or "ปิด") end)
        pcall(function() cardFile:SetValue(lastFile) end)
        pcall(function() cardCombat:SetValue((cb.blockOn and "กัน " or "") .. (cb.strikeOn and "ตี " or "") .. "· " .. cb.status .. (" | ส่ง Move %d Strike %d Block %d"):format(cb.sent.move, cb.sent.strike, cb.sent.block)) end)
        pcall(function() cardHits:SetValue(("%d (arg3 true %d / false %d)"):format(cb.hit.total, cb.hit.a3true, cb.hit.a3false)) end)
        pcall(function() repProg:SetContent(("ยิงแล้ว %d ครั้ง | ล่าสุด: %s | จำไว้ %d remote"):format(replay.count, replay.last, #rec.order)) end)
        pcall(function() srcProg:SetContent(srcOpt.progress ~= "" and srcOpt.progress or "ไม่ได้ทำงาน") end)
        -- การ์ด "ยังทำไม่ได้": ถ้า Spy เคยเห็น remote ที่เกี่ยวข้อง ให้บอกจำนวน (ยังไม่ใช่ว่าฟีเจอร์พร้อม)
        for _, pc in ipairs(pendingCards) do
            local hit = 0
            for path, c in pairs(spy.counts) do
                local lp = path:lower()
                for _, rn in ipairs(pc.remotes) do
                    if lp:find(rn:lower(), 1, true) then hit += c.out + c.inn break end
                end
            end
            pcall(function()
                pc.card:SetValue(hit > 0 and ("เห็น remote แล้ว " .. hit .. " ครั้ง · ยังทำไม่ได้") or "ยังทำไม่ได้")
            end)
        end
        pcall(function()
            liveP:SetContent(("Spy: %s | บันทึกรวม %d | ขาออก: %s\nFX ที่ปิดไว้: %d | Anti-AFK: %s\nไฟล์ล่าสุด: %s"):format(
                spy.on and "เปิด" or "ปิด", spy.total, (hookAvailable and env.__TripleXCG_hooked) and "ได้" or "ไม่ได้",
                fx.count, afk.on and "เปิด" or "ปิด", lastFile))
        end)
        task.wait(0.8)
    end
end)

end, function(e) return debug.traceback(tostring(e), 2) end)
if not __tx_ok then __txNotice("สคริปต์ error: " .. tostring(__tx_err), 90, true) end
