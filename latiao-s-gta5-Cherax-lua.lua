package.path = FileMgr.GetMenuRootPath() .. "\\Lua\\?.lua;"
require("natives/natives")

-- =======================================

local attackScanAddr = nil
local attackCallAddr = nil

--- 获取缓存的 call 地址（首次调用时扫描）
--- @return number|nil
local function GetattackCallAddr()
    if not attackScanAddr then
        attackScanAddr = Memory.Scan("E8 ? ? ? ? 66 90 FF C5", "GTA5_Enhanced.exe")
        if attackScanAddr and attackScanAddr ~= 0 then
            attackCallAddr = Memory.Rip(attackScanAddr + 1)
        end
    end
    return attackCallAddr
end

--- 发送一次攻击
--- @param callAddr      number  已解析的 call 地址
--- @param sourcePedAddr number  攻击者 Ped 地址
--- @param targetPedAddr number  目标 Ped 地址
--- @param pos           table   目标坐标 {x, y, z}
--- @param weapon        number  武器 hash（如 Utils.Joaat("WEAPON_TRANQUILIZER")）
--- @param damage        number  伤害值
--- @return boolean 成功与否
local function SendAttack(callAddr, sourcePedAddr, targetPedAddr, pos, weapon, damage)
    if not callAddr or callAddr == 0 then
        return false
    end
    if not sourcePedAddr or sourcePedAddr == 0 then
        return false
    end
    if not targetPedAddr or targetPedAddr == 0 then
        return false
    end
    if not pos then
        return false
    end

    local posMem = Memory.Alloc(12)
    Memory.WriteFloat(posMem, pos.x)
    Memory.WriteFloat(posMem + 4, pos.y)
    Memory.WriteFloat(posMem + 8, pos.z + 1)

    Memory.LuaCallCFunction(callAddr, sourcePedAddr, -- source
    targetPedAddr, -- target
    posMem, -- position
    0, -- hit_component
    1, -- override
    weapon or 0, -- weapon
    damage or 0.0, -- damage
    0, -- tire
    0, -- suspension
    528401, -- flags
    0, 0, 0, 0, 0, 0, 0, -- action results / bools
    0 -- impact direction
    )

    Memory.Free(posMem)
    return true
end
--- 收集场景中所有 CVehicle 指针。
local function allVehiclePointer()
    local Vehicles = {}
    for i = 0, PoolMgr.GetMaxVehicleCount() do
        local Vehicle = PoolMgr.GetCVehicle(i)
        if Vehicle then
            table.insert(Vehicles, Vehicle)
        end
    end
    return Vehicles
end

--- 收集场景中所有 CPed 指针。
local function allpedPointer()
    local peds = {}
    for i = 0, PoolMgr.GetMaxPedCount() do
        local ped = PoolMgr.GetCPed(i)
        if ped then
            table.insert(peds, ped)
        end
    end
    return peds
end

--- 收集场景中所有 CPickup 指针。
local function allpickupPointer()
    local pickups = {}
    for i = 0, PoolMgr.GetMaxPickupCount() do
        local pickup = PoolMgr.GetCPickup(i)
        if pickup then
            table.insert(pickups, pickup)
        end
    end
    return pickups
end

--- 对每个非玩家 ped 执行 action(pedHandle)。
local function AllpedHandleAction(action)
    for _, pedPointer in ipairs(allpedPointer()) do
        if not pedPointer:IsPlayer() then
            action(GTA.PointerToHandle(pedPointer))
        end
    end
end
local function AllVehicleHandleAction(action)
    for _, VehiclePointer in ipairs(allVehiclePointer()) do
        -- if not VehiclePointer:IsPlayer() then
        action(GTA.PointerToHandle(VehiclePointer))
        -- end
    end
end

--- 对每个 pickup 执行 action(pickupHandle)。
local function AllpickupHandleAction(action)
    for _, pickupPointer in ipairs(allpickupPointer()) do
        action(GTA.PointerToHandle(pickupPointer))
    end
end

-- ============================================================
-- GUI 注册
-- ============================================================

local WORLD_FEATURES = {"RIOTMODE", "CopsDispatch", "EVERYONEIGNORE", "TPPEDTOME", "GIVEALLRP", "REMOVEPEDweapon",
                        "PEDFREEZE", "killallped", "TPPickupTOME", "CreateRandomPed", "Test", "LoopTest",
                        "canattackFRIENDLY", "TPPEDTOMEANDKILL", "TGDH", "latiaovehcrashall", "TESTScriptEvent",
                        "latiaogiveall", "latiaoBOUNTY", "ALLPLAYERWXSWJS", "GHOSTALL", "NOGHOSTALL", "KILLALLPLAYER",
                        "latiaokickall", "latiaohostkickall", "latiaokickme", "LATIAOKICKALLVEH", "LATIAOKICKALLVEH",
                        "LATIAO_ENERGY_PARACHUTE", "LATIAO_SEND_UFO", "LATIAO_START_DISPATCH", "LATIAO_FORCE_PIZZA",
                        "LATIAO_INVALID_START_KICK", "TPVEHTOME"}

local QUEST_FEATURES = {"dcqz", "xdqz", "mrqz", "hzqz"}

local function latiaolua()
    if ClickGUI.BeginCustomChildWindow("世界") then
        for _, name in ipairs(WORLD_FEATURES) do
            ClickGUI.RenderFeature(Utils.Joaat(name))
        end
        ClickGUI.EndCustomChildWindow()
    end

    if ClickGUI.BeginCustomChildWindow("任务") then
        for _, name in ipairs(QUEST_FEATURES) do
            ClickGUI.RenderFeature(Utils.Joaat(name))
        end
        ClickGUI.EndCustomChildWindow()
    end
end

-- ============================================================
-- 世界功能
-- ============================================================

FeatureMgr.AddFeature(Utils.Joaat("RIOTMODE"), "npc暴动模式", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        MISC.SET_RIOT_MODE_ENABLED(false)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("CopsDispatch"), "不刷警察", eFeatureType.Toggle, "", function(This)
    PLAYER.SET_DISPATCH_COPS_FOR_PLAYER(GTA.GetLocalPlayerId(), This:IsToggled())
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("EVERYONEIGNORE"), "所有人npc无视", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        PED.SET_PED_RESET_FLAG(GTA.PointerToHandle(GTA.GetLocalPed()), 124, true)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("TPPEDTOME"), "传送所有NPC到我", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        local pos = GTA.GetLocalPed().Position
        AllpedHandleAction(function(ped)
            if NETWORK.NETWORK_HAS_CONTROL_OF_ENTITY(ped) then
                ENTITY.SET_ENTITY_COORDS(ped, pos.x, pos.y, pos.z, false, false, false)
            else
                GTA.GiveControl(GTA.GetLocalPlayerId(), ped)
            end
        end)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("TPPEDTOMEANDKILL"), "传送所有NPC到我并且杀死", eFeatureType.Toggle, "",
    function(This)
        if This:IsToggled() then
            local pos = GTA.GetLocalPed().Position
            AllpedHandleAction(function(ped)
                if NETWORK.NETWORK_HAS_CONTROL_OF_ENTITY(ped) then
                    ENTITY.SET_ENTITY_COORDS(ped, pos.x, pos.y, pos.z, false, false, false)
                    ENTITY.SET_ENTITY_HEALTH(ped, 0, GTA.GetLocalPed(), 0)
                else
                    GTA.GiveControl(GTA.GetLocalPlayerId(), ped)
                end
            end)
        end
    end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

-- FeatureMgr.AddFeature(Utils.Joaat("GIVEALLRP"), "给所有人刷经验", eFeatureType.Toggle, "", function(This)
--     if This:IsToggled() then
--         GTA.TriggerScriptEvent(-1, 968269233, GTA.GetLocalPlayerId(), -1, 4, 21, 1, 1, 1)
--     end
-- end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("REMOVEPEDweapon"), "移除所有NPC武器", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        AllpedHandleAction(function(ped)
            if NETWORK.NETWORK_HAS_CONTROL_OF_ENTITY(ped) then
                WEAPON.REMOVE_ALL_PED_WEAPONS(ped)
            else
                GTA.GiveControl(GTA.GetLocalPlayerId(), ped)
            end
        end)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("PEDFREEZE"), "冻结所有ped", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        AllpedHandleAction(function(ped)
            if NETWORK.NETWORK_HAS_CONTROL_OF_ENTITY(ped) then
                TASK.CLEAR_PED_TASKS(ped)
            else
                GTA.GiveControl(GTA.GetLocalPlayerId(), ped)
            end
        end)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("killallped"), "杀死所有ped", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        AllpedHandleAction(function(ped)
            if NETWORK.NETWORK_HAS_CONTROL_OF_ENTITY(ped) then
                ENTITY.SET_ENTITY_HEALTH(ped, 0, GTA.GetLocalPed(), 0)
            else
                GTA.GiveControl(GTA.GetLocalPlayerId(), ped)
            end
        end)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("TPPickupTOME"), "传送所有拾取物到我", eFeatureType.Toggle, "",
    function(This)
        if This:IsToggled() then
            local pos = GTA.GetLocalPed().Position
            AllpickupHandleAction(function(pickup)
                if NETWORK.NETWORK_HAS_CONTROL_OF_PICKUP(pickup) then
                    ENTITY.SET_ENTITY_COORDS(pickup, pos.x, pos.y, pos.z, false, false, false)
                else
                    GTA.GiveControl(GTA.GetLocalPlayerId(), pickup)
                end
            end)
        end
    end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("CreateRandomPed"), "CreateRandomPed", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        local pos = GTA.GetLocalPed().Position
        GTA.CreateRandomPed(pos.x, pos.y, pos.z)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("canattackFRIENDLY"), "canattackFRIENDLY", eFeatureType.Toggle, "", function(This)
    PED.SET_CAN_ATTACK_FRIENDLY(PLAYER.PLAYER_PED_ID(), This:IsToggled(), false)
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("Test"), "test", eFeatureType.Button, "", function()
    print("test")
end)

FeatureMgr.AddFeature(Utils.Joaat("TGDH"), "跳过对话和HUD_help", eFeatureType.Button, "", function()
    AUDIO.STOP_SCRIPTED_CONVERSATION(false)
    HUD.CLEAR_ALL_HELP_MESSAGES()
end)

local loopTestWasToggled = false
FeatureMgr.AddFeature(Utils.Joaat("LoopTest"), "LoopTest", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        print("Looptest")
        loopTestWasToggled = true
    elseif loopTestWasToggled then
        print("loopend")
        loopTestWasToggled = false
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("latiaovehcrashall"), "载具伞崩全局", eFeatureType.Button, "", function()
    local ruinerHash = Utils.Joaat("Ruiner2")
    local juiceHash = Utils.Joaat("prop_juicestand")

    STREAMING.REQUEST_MODEL(ruinerHash)
    STREAMING.REQUEST_MODEL(juiceHash)
    Script.Yield(1000)

    local vehicle = GTA.SpawnVehicle(ruinerHash, 0, 0, 0, 0, true, true)
    PED.SET_PED_INTO_VEHICLE(PLAYER.PLAYER_PED_ID(), vehicle, -1)
    ENTITY.SET_ENTITY_COORDS_NO_OFFSET(vehicle, 0, 0, 800, false, true, true)
    VEHICLE.VEHICLE_SET_PARACHUTE_MODEL_OVERRIDE(vehicle, juiceHash)

    for _ = 1, 10 do
        Script.Yield(1000)
        VEHICLE.VEHICLE_START_PARACHUTING(vehicle, true)
    end
end)

FeatureMgr.AddFeature(Utils.Joaat("TESTScriptEvent"), "TESTScriptEvent", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        -- Script.QueueJob(function()
        -- Script.Yield(5000)
        GTA.TriggerScriptEvent(-1, 1517551547, GTA.GetLocalPlayerId(), -1)

        -- end)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

-- ============================================================
-- 收藏品 / 悬赏
-- ============================================================

-- FeatureMgr.AddFeature(Utils.Joaat("latiaogiveall"), "给与所有收藏品", eFeatureType.Button, "", function()
--     local TYPES = {
--         [2] = 2,
--         [4] = 21,
--         [5] = 7, -- Shipwrecks (Outfit Scraps)
--         [9] = 100,
--         [16] = 25, -- Snowmen
--         [17] = 1, -- G's Cache
--         [19] = 5, -- Los Santos Tags
--         [21] = 36
--     }

--     for ctype, count in pairs(TYPES) do
--         for i = 0, count - 1 do
--             GTA.TriggerScriptEvent(-1, 968269233, GTA.GetLocalPlayerId(), -1, ctype, i, 1, 1, 1)
--             Script.Yield(0)
--         end
--     end
-- end)

FeatureMgr.AddFeature(Utils.Joaat("latiaoBOUNTY"), "给与所有悬赏", eFeatureType.Button, "", function()
    for id = 0, 31 do
        if Players.GetById(id) then
            local v1 = ScriptGlobal.GetInt(1923118 + 9)
            local v2 = ScriptGlobal.GetInt(1923118 + 10)

            GTA.TriggerScriptEvent(-1, 1517551547, GTA.GetLocalPlayerId(), -1, id, 0, 10000, 0, 1, 0, 0, 0, 0, 0, 0, 0,
                0, 0, 0, 0, 0, 0, 0, v1, v2)

            Script.Yield(0)
        end
    end
end)

-- ============================================================
-- 任务前置
-- ============================================================

FeatureMgr.AddFeature(Utils.Joaat("dcqz"), "完成赌场前置", eFeatureType.Button, "", function()
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_ACCESSPOINTS"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_POI"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_BITSET1"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_BITSET0"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_KEYLEVELS"), 2)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_DISRUPTSHIP"), 3)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_MODVEH"), 3)
end)

FeatureMgr.AddFeature(Utils.Joaat("xdqz"), "完成小岛前置", eFeatureType.Button, "", function()
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_BS_ENTR"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_BS_GEN"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_BS_ABIL"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_APPROACH"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_WEAPONS"), 5)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_TARGET"), 1)
    Stats.SetInt(Utils.Joaat("MP0_H4_MISSIONS"), -1)
end)

FeatureMgr.AddFeature(Utils.Joaat("mrqz"), "完成末日前置", eFeatureType.Button, "", function()
    Stats.SetInt(Utils.Joaat("MP0_GANGOPS_FLOW_MISSION_PROG"), -1)
end)

FeatureMgr.AddFeature(Utils.Joaat("hzqz"), "完成豪宅前置", eFeatureType.Button, "", function()
    Stats.SetInt(Utils.Joaat("MP0_K26_GENERAL_BS"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_GENERAL_BS2"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_ROBBERY_PROG"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_SCOPING_BS"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_POI_BS"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_HEIST_TARGET"), 0)
end)

-- ============================================================
-- 玩家选项
-- ============================================================

ClickGUI.AddPlayerTab("latiao'lua", function()
    if ClickGUI.BeginCustomChildWindow("latiao'lua Main") then
        local playerId = Utils.GetSelectedPlayer()
        ClickGUI.RenderFeature(Utils.Joaat("Playertest"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("GHOSTPLAYER"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("LOOPexplodePlayer"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("LOOPYZNLQ"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("WXSWJS"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("KILLPLAYER"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("playerLATIAO_ENERGY_PARACHUTE"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("playerLATIAO_SEND_UFO"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("playerLATIAO_START_DISPATCH"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("playerLATIAO_FORCE_PIZZA"), playerId)
        ClickGUI.RenderFeature(Utils.Joaat("playerLATIAO_INVALID_START_KICK"), playerId)
        ClickGUI.EndCustomChildWindow()
    end
end)

--- 把 AddPlayerFeature 返回的所有索引都注册成 OnTick。
local function registerPlayerFeatureOnTick(hashes)
    for _, hash in pairs(hashes) do
        local feature = FeatureMgr.GetFeature(hash)
        if feature then
            feature:RegisterCallbackTrigger(eCallbackTrigger.OnTick)
        end
    end
end
-- local GSBD_KICKING_BASE = 1877205

FeatureMgr.AddPlayerFeature(Utils.Joaat("Playertest"), "Playertest", eFeatureType.Button, "", function(This)
    GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), -800312339, GTA.GetLocalPlayerId(), 61, 77)
    GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), 921195243, GTA.GetLocalPlayerId(), 0)
end)

FeatureMgr.AddPlayerFeature(Utils.Joaat("GHOSTPLAYER"), "与他被动", eFeatureType.Button, "", function(This)
    NETWORK.SET_REMOTE_PLAYER_AS_GHOST(This:GetPlayerIndex(), true)
end)

registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("LOOPexplodePlayer"), "实名循环爆炸",
    eFeatureType.Toggle, "", function(This)
        if not This:IsToggled() then
            return
        end

        local pos = Players.GetCPed(This:GetPlayerIndex()).Position
        local args = CExplosionArgs.New(0, pos)
        args.EntExplosionOwner = GTA.GetLocalPed()
        GTA.AddExplosion(args)
    end))

registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("LOOPYZNLQ"), "循环无伤原子能枪",
    eFeatureType.Toggle, "", function(This)
        if not This:IsToggled() then
            return
        end

        local pos = Players.GetCPed(This:GetPlayerIndex()).Position
        local args = CExplosionArgs.New(70, pos)
        args.NoDamage = true
        args.NoFx = true
        GTA.AddExplosion(args)
    end))

-- ============================================================
-- 单玩家：无限死亡击杀
-- ============================================================

registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("WXSWJS"), "无限死亡击杀",
    eFeatureType.Toggle, "", function(This)
        if not This:IsToggled() then
            return
        end

        local ped = Players.GetCPed(This:GetPlayerIndex())

        local callAddr = GetattackCallAddr()

        local localPed = GTA.GetLocalPed()

        GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), 800157557, GTA.GetLocalPlayerId(), -1, 225624744)

        SendAttack(callAddr, (localPed and localPed:GetAddress()) or 0, ped:GetAddress(), ped.Position,
            Utils.Joaat("WEAPON_TRANQUILIZER"), 0.0)
    end))

registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("KILLPLAYER"), "普通击杀", eFeatureType.Toggle,
    "", function(This)
        if not This:IsToggled() then
            return
        end

        local ped = Players.GetCPed(This:GetPlayerIndex())

        local callAddr = GetattackCallAddr()

        local localPed = GTA.GetLocalPed()

        -- GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), 800157557, GTA.GetLocalPlayerId(), -1, 225624744)

        SendAttack(callAddr, (localPed and localPed:GetAddress()) or 0, ped:GetAddress(), ped.Position,
            Utils.Joaat("weapon_pistol"), 1000.0)
    end))
registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("playerLATIAO_ENERGY_PARACHUTE"),
    "开启拉机能量跳伞", eFeatureType.Toggle, "", function(This)
        if not This:IsToggled() then
            return
        end
        GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), 1450115979, GTA.GetLocalPlayerId(), -1, 267, -1)
    end))

registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("playerLATIAO_SEND_UFO"), "送上ufo",
    eFeatureType.Toggle, "", function(This)
        if not This:IsToggled() then
            return
        end
        GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), 1450115979, GTA.GetLocalPlayerId(), -1, 314, -1)
    end))

registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("playerLATIAO_START_DISPATCH"),
    "开启派遣工作", eFeatureType.Toggle, "", function(This)
        if not This:IsToggled() then
            return
        end
        GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), 1450115979, GTA.GetLocalPlayerId(), -1, 339, -1)
    end))

registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("playerLATIAO_FORCE_PIZZA"), "强制送披萨",
    eFeatureType.Toggle, "", function(This)
        if not This:IsToggled() then
            return
        end
        GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), 1450115979, GTA.GetLocalPlayerId(), -1, 340, -1)
    end))

registerPlayerFeatureOnTick(FeatureMgr.AddPlayerFeature(Utils.Joaat("playerLATIAO_INVALID_START_KICK"),
    "无效开始任务踢", eFeatureType.Toggle, "", function(This)
        if not This:IsToggled() then
            return
        end
        GTA.TriggerScriptEvent(1 << This:GetPlayerIndex(), 1450115979, GTA.GetLocalPlayerId(), -1, 1)
    end))
-- ============================================================
-- 全体玩家：无限死亡击杀
-- ============================================================

FeatureMgr.AddFeature(Utils.Joaat("ALLPLAYERWXSWJS"), "全体无限死亡击杀", eFeatureType.Toggle, "",
    function(This)
        if not This:IsToggled() then
            return
        end

        local callAddr = GetattackCallAddr()

        local localPed = GTA.GetLocalPed()

        local localPlayerId = GTA.GetLocalPlayerId()
        local localPedAddr = localPed:GetAddress()

        -- 遍历所有玩家（含自己以外的其他玩家）
        for playerId = 0, 31 do
            if playerId ~= localPlayerId then
                local targetPed = Players.GetCPed(playerId)
                if targetPed then
                    GTA.TriggerScriptEvent(-1, 800157557, GTA.GetLocalPlayerId(), -1, 225624744)

                    SendAttack(callAddr, localPedAddr, targetPed:GetAddress(), targetPed.Position,
                        Utils.Joaat("WEAPON_TRANQUILIZER"), 0.0)
                end
            end
        end
    end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)
FeatureMgr.AddFeature(Utils.Joaat("GHOSTALL"), "对所有人被动", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        for playerId = 0, 31 do
            if playerId ~= GTA.GetLocalPlayerId() then
                NETWORK.SET_REMOTE_PLAYER_AS_GHOST(playerId, true)
            end
        end

    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)
FeatureMgr.AddFeature(Utils.Joaat("NOGHOSTALL"), "取消对所有人被动", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        for playerId = 0, 31 do
            if playerId ~= GTA.GetLocalPlayerId() then
                NETWORK.SET_REMOTE_PLAYER_AS_GHOST(playerId, false)
            end
        end

    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)
FeatureMgr.AddFeature(Utils.Joaat("KILLALLPLAYER"), "全体普通击杀", eFeatureType.Toggle, "", function(This)
    if not This:IsToggled() then
        return
    end

    local callAddr = GetattackCallAddr()
    local localPed = GTA.GetLocalPed()
    local localPlayerId = GTA.GetLocalPlayerId()
    local localPedAddr = localPed:GetAddress()

    -- 遍历所有玩家（含自己以外的其他玩家）
    for playerId = 0, 31 do
        if playerId ~= localPlayerId then
            local targetPed = Players.GetCPed(playerId)
            if targetPed then
                -- GTA.TriggerScriptEvent(-1, 800157557, GTA.GetLocalPlayerId(), -1, 225624744)

                SendAttack(callAddr, localPedAddr, targetPed:GetAddress(), targetPed.Position,
                    Utils.Joaat("weapon_pistol"), 100.0)
            end
        end
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

EventMgr.RegisterHandler(eLuaEvent.ON_PLAYER_JOIN, function(playerId)

    Logger.LogInfo(string.format("[JOIN] ID: %d | NAME: %s | IP: %s", playerId, Players.GetName(playerId),
        Players.GetNetAddress(playerId)))
    -- Send(playerId)
end)

FeatureMgr.AddFeature(Utils.Joaat("latiaokickall"), "无效任务踢", eFeatureType.Button, "", function()
    GTA.TriggerScriptEvent(-1, 968269233, GTA.GetLocalPlayerId(), -1, 4, -1, 1, 1)
end)
FeatureMgr.AddFeature(Utils.Joaat("latiaohostkickall"), "hostkickall", eFeatureType.Button, "", function()

    for playerId = 0, 31 do
        if playerId ~= GTA.GetLocalPlayerId() then
            NETWORK.NETWORK_SESSION_KICK_PLAYER(playerId)
        end
    end

end)
FeatureMgr.AddFeature(Utils.Joaat("latiaokickme"), "kickme", eFeatureType.Button, "", function()

    NETWORK.NETWORK_SESSION_KICK_PLAYER(GTA.GetLocalPlayerId())

    -- end)

end)
FeatureMgr.AddFeature(Utils.Joaat("LATIAOKICKALLVEH"), "所有人踢出载具", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        GTA.TriggerScriptEvent(-1, -503325966, GTA.GetLocalPlayerId(), -1, 1)

    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)
FeatureMgr.AddFeature(Utils.Joaat("LATIAO_ENERGY_PARACHUTE"), "开启拉机能量跳伞", eFeatureType.Toggle, "",
    function(This)
        if This:IsToggled() then
            GTA.TriggerScriptEvent(-1, 1450115979, GTA.GetLocalPlayerId(), -1, 267, -1)
        end
    end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("LATIAO_SEND_UFO"), "送上ufo", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        GTA.TriggerScriptEvent(-1, 1450115979, GTA.GetLocalPlayerId(), -1, 314, -1)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("LATIAO_START_DISPATCH"), "开启派遣工作", eFeatureType.Toggle, "",
    function(This)
        if This:IsToggled() then
            GTA.TriggerScriptEvent(-1, 1450115979, GTA.GetLocalPlayerId(), -1, 339, -1)
        end
    end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("LATIAO_FORCE_PIZZA"), "强制送披萨", eFeatureType.Toggle, "", function(This)
    GTA.TriggerScriptEvent(-1, 1450115979, GTA.GetLocalPlayerId(), -1, 340, -1)
end):RegisterCallbackTrigger(eCallbackTrigger.OnClick)

FeatureMgr.AddFeature(Utils.Joaat("LATIAO_INVALID_START_KICK"), "无效开始任务踢", eFeatureType.Toggle, "",
    function(This)
        GTA.TriggerScriptEvent(-1, 1450115979, GTA.GetLocalPlayerId(), -1, 1)
    end):RegisterCallbackTrigger(eCallbackTrigger.OnClick)
FeatureMgr.AddFeature(Utils.Joaat("TPVEHTOME"), "传送所有车到我", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        local pos = GTA.GetLocalPed().Position
        AllVehicleHandleAction(function(Vehicle)
            -- if NETWORK.NETWORK_HAS_CONTROL_OF_ENTITY(Vehicle) then
            ENTITY.SET_ENTITY_COORDS(Vehicle, pos.x, pos.y, pos.z, false, false, false)
            -- else
            -- GTA.GiveControl(GTA.GetLocalPlayerId(), Vehicle)
            -- end
        end)
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)
ClickGUI.AddTab("latiao's lua", latiaolua)
