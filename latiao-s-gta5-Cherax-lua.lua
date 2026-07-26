package.path = FileMgr.GetMenuRootPath() .. "\\Lua\\?.lua;"
require("natives/natives")
local INT_MAX = 2147483647.0
local INT_MIN = -2147483647.0
function allpedHandle()
    local handles = {}
    for i = 0, PoolMgr.GetMaxPedCount() do
        local ped = PoolMgr.GetCPed(i)
        if ped then
            table.insert(handles, GTA.PointerToHandle(ped))
        end
    end
    return handles
end
function allpedPointer()
    local peds = {}
    for i = 0, PoolMgr.GetMaxPedCount() do
        local ped = PoolMgr.GetCPed(i)
        if ped then
            -- print(ped)
            table.insert(peds, ped)
        end
    end

    return peds
end

function AllpedHandleAction(action)
    for _, pedHandle in ipairs(allpedPointer()) do
        if not pedHandle:IsPlayer() then
            local ped = GTA.PointerToHandle(pedHandle)
            action(ped)
            -- print("PointerToHandle"..ped)
        end
    end
end

function allpickupPointer() -- GetCPickup
    local pickups = {}
    for i = 0, PoolMgr.GetMaxPickupCount() do
        local pickup = PoolMgr.GetCPickup(i)
        if pickup then
            table.insert(pickups, pickup)
        end
    end
    return pickups
end
function AllpickupHandleAction(action)
    for _, pickupHandle in ipairs(allpickupPointer()) do

        local pickup = GTA.PointerToHandle(pickupHandle)
        action(pickup)

    end
end

-- function isplayer(ent)
--     if ent == ent.IsPlayer() then
--         -- print(ent)
--         return true
--     end
-- end

local function latiaolua()
    if ClickGUI.BeginCustomChildWindow("世界") then
        ClickGUI.RenderFeature(Utils.Joaat("RIOTMODE"))
        ClickGUI.RenderFeature(Utils.Joaat("CopsDispatch"))
        ClickGUI.RenderFeature(Utils.Joaat("EVERYONEIGNORE"))
        ClickGUI.RenderFeature(Utils.Joaat("TPPEDTOME"))
        ClickGUI.RenderFeature(Utils.Joaat("GIVEALLRP"))
        ClickGUI.RenderFeature(Utils.Joaat("REMOVEPEDweapon"))
        ClickGUI.RenderFeature(Utils.Joaat("PEDFREEZE"))
        ClickGUI.RenderFeature(Utils.Joaat("killallped"))
        ClickGUI.RenderFeature(Utils.Joaat("TPPickupTOME"))
        ClickGUI.RenderFeature(Utils.Joaat("CreateRandomPed"))
        ClickGUI.RenderFeature(Utils.Joaat("Test"))
        ClickGUI.RenderFeature(Utils.Joaat("LoopTest"))
        ClickGUI.RenderFeature(Utils.Joaat("canattackFRIENDLY"))
        ClickGUI.RenderFeature(Utils.Joaat("TPPEDTOMEANDKILL"))
        ClickGUI.RenderFeature(Utils.Joaat("TGDH"))
        -- ClickGUI.RenderFeature(Utils.Joaat("latiaopedcrashall"))
        ClickGUI.RenderFeature(Utils.Joaat("latiaovehcrashall"))

        ClickGUI.EndCustomChildWindow()
    end

    if ClickGUI.BeginCustomChildWindow("任务") then
        ClickGUI.RenderFeature(Utils.Joaat("dcqz"))
        ClickGUI.RenderFeature(Utils.Joaat("xdqz"))
        ClickGUI.RenderFeature(Utils.Joaat("mrqz"))
        ClickGUI.RenderFeature(Utils.Joaat("hzqz"))
        ClickGUI.EndCustomChildWindow()
    end
end

FeatureMgr.AddFeature(Utils.Joaat("RIOTMODE"), "npc暴动模式", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        MISC.SET_RIOT_MODE_ENABLED(false)

    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

local CopsDispatchloopwasToggled = false
FeatureMgr.AddFeature(Utils.Joaat("CopsDispatch"), "不刷警察", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then

        PLAYER.SET_DISPATCH_COPS_FOR_PLAYER(GTA.GetLocalPlayerId(), true)
        -- print(GTA.GetLocalPlayerId())

        CopsDispatchloopwasToggled = true

    else
        if CopsDispatchloopwasToggled then
            PLAYER.SET_DISPATCH_COPS_FOR_PLAYER(GTA.GetLocalPlayerId(), false)

            CopsDispatchloopwasToggled = false

        end
    end

end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("EVERYONEIGNORE"), "所有人npc无视", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        PED.SET_PED_RESET_FLAG(GTA.PointerToHandle(GTA.GetLocalPed()), 124, true);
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
        -- end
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
            -- end
        end

    end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("GIVEALLRP"), "给所有人刷经验", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then

        -- for _, pedHandle in ipairs(allpedHandle()) do
        --     local pos = GetEntityPosition(GTA.PointerToHandle(GTA.GetLocalPed()))
        --     if not CPed.IsPlayer(ent) then
        --         ENTITY.SET_ENTITY_COORDS(pedHandle, pos.x, pos.y, pos.z, false, false, false)
        --     end
        -- end

    end

end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("REMOVEPEDweapon"), "移除所有npc武器", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then

        AllpedHandleAction(function(ped)
            if NETWORK.NETWORK_HAS_CONTROL_OF_ENTITY(ped) then
                WEAPON.REMOVE_ALL_PED_WEAPONS(ped)
            else
                GTA.GiveControl(GTA.GetLocalPlayerId(), ped)
            end
        end)
        -- end)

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

FeatureMgr.AddFeature(Utils.Joaat("Test"), "test", eFeatureType.Button, "", function(This)
    -- print(CPed.IsPlayer())
    print("test")
end)

FeatureMgr.AddFeature(Utils.Joaat("TGDH"), "跳过对话和HUD_help", eFeatureType.Button, "", function(This)
    AUDIO.STOP_SCRIPTED_CONVERSATION(false)
    HUD.CLEAR_ALL_HELP_MESSAGES()
end)

local TESTloopwasToggled = false

FeatureMgr.AddFeature(Utils.Joaat("LoopTest"), "LoopTest", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        print("Looptest")
        TESTloopwasToggled = true
    else
        if TESTloopwasToggled then
            print("loopend")
            TESTloopwasToggled = false
        end
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)
local canattackFRIENDLY = false

FeatureMgr.AddFeature(Utils.Joaat("canattackFRIENDLY"), "canattackFRIENDLY", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then
        PED.SET_CAN_ATTACK_FRIENDLY(PLAYER.PLAYER_PED_ID(), true, false)
        canattackFRIENDLY = true
    else
        if canattackFRIENDLY then
            PED.SET_CAN_ATTACK_FRIENDLY(PLAYER.PLAYER_PED_ID(), false, false)
            canattackFRIENDLY = false
        end
    end
end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)
FeatureMgr.AddFeature(Utils.Joaat("latiaovehcrashall"), "载具伞崩全局", eFeatureType.Button, "", function(This)

    Ruiner2_hash = Utils.Joaat("Ruiner2")
    juicestand_hash = Utils.Joaat("prop_juicestand")
    STREAMING.REQUEST_MODEL(Ruiner2_hash)
    STREAMING.REQUEST_MODEL(juicestand_hash)
    Script.Yield(1000)

    local Ruiner2 = GTA.SpawnVehicle(Ruiner2_hash, 0, 0, 0, 0, true, true)

    PED.SET_PED_INTO_VEHICLE(PLAYER.PLAYER_PED_ID(), Ruiner2, -1)
    ENTITY.SET_ENTITY_COORDS_NO_OFFSET(Ruiner2, 0, 0, 800, false, true, true)

    VEHICLE.VEHICLE_SET_PARACHUTE_MODEL_OVERRIDE(Ruiner2, juicestand_hash)

    for i = 1, 10, 1 do

        Script.Yield(1000)

        VEHICLE.VEHICLE_START_PARACHUTING(Ruiner2, true)
    end

end)

-- FeatureMgr.AddFeature(Utils.Joaat("latiaopedcrashall"), "人物伞崩全局", eFeatureType.Button, "", function(This)
--     object_hash = Utils.Joaat("prop_beach_parasol_03")
--     GADGE_hash = Utils.Joaat("GADGET_PARACHUTE")
--     STREAMING.REQUEST_MODEL(object_hash)
--     STREAMING.REQUEST_MODEL(GADGE_hash)
--     Script.Yield(1000)
--     PLAYER.SET_PLAYER_PARACHUTE_MODEL_OVERRIDE(PLAYER.PLAYER_ID(), object_hash)
--     PLAYER.SET_PLAYER_PARACHUTE_PACK_MODEL_OVERRIDE(PLAYER.PLAYER_ID(), object_hash)

--     WEAPON.GIVE_DELAYED_WEAPON_TO_PED(PLAYER.PLAYER_PED_ID(), GADGE_hash, INT_MAX, false)
--     -- Script.Yield(1000)
--     for i = 1, 5, 1 do

--         ENTITY.SET_ENTITY_COORDS_NO_OFFSET(PLAYER.PLAYER_PED_ID(), 0, 0, 500, 0, 0, 1)
--         WEAPON.GIVE_DELAYED_WEAPON_TO_PED(PLAYER.PLAYER_PED_ID(), GADGE_hash, INT_MAX, false)
--         Script.Yield(1000)
--         PED.FORCE_PED_TO_OPEN_PARACHUTE(PLAYER.PLAYER_PED_ID())
--         Script.Yield(2000)
--     end

-- end)

FeatureMgr.AddFeature(Utils.Joaat("dcqz"), "完成赌场前置", eFeatureType.Button, "", function(This)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_ACCESSPOINTS"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_POI"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_BITSET1"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_BITSET0"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_KEYLEVELS"), 2)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_DISRUPTSHIP"), 3)
    Stats.SetInt(Utils.Joaat("MP0_H3OPT_MODVEH"), 3)
end)

FeatureMgr.AddFeature(Utils.Joaat("xdqz"), "完成小岛前置", eFeatureType.Button, "", function(This)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_BS_ENTR"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_BS_GEN"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_BS_ABIL"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_APPROACH"), -1)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_WEAPONS"), 5)
    Stats.SetInt(Utils.Joaat("MP0_H4CNF_TARGET"), 1)
    Stats.SetInt(Utils.Joaat("MP0_H4_MISSIONS"), -1)
end)

FeatureMgr.AddFeature(Utils.Joaat("mrqz"), "完成末日前置", eFeatureType.Button, "", function(This)
    Stats.SetInt(Utils.Joaat("MP0_GANGOPS_FLOW_MISSION_PROG"), -1)

end)
FeatureMgr.AddFeature(Utils.Joaat("hzqz"), "完成豪宅前置", eFeatureType.Button, "", function(This)
    Stats.SetInt(Utils.Joaat("MP0_K26_GENERAL_BS"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_GENERAL_BS2"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_ROBBERY_PROG"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_SCOPING_BS"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_POI_BS"), -1)
    Stats.SetInt(Utils.Joaat("MP0_K26_HEIST_TARGET"), 0)

end)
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

ClickGUI.AddPlayerTab("latiao'lua", function()

    if ClickGUI.BeginCustomChildWindow("latiao'lua Main") then
        ClickGUI.RenderFeature(Utils.Joaat("Playertest"), Utils.GetSelectedPlayer())
        ClickGUI.RenderFeature(Utils.Joaat("GHOSTPLAYER"), Utils.GetSelectedPlayer())
        ClickGUI.RenderFeature(Utils.Joaat("LOOPexplodePlayer"), Utils.GetSelectedPlayer())
        ClickGUI.RenderFeature(Utils.Joaat("LOOPYZNLQ"), Utils.GetSelectedPlayer())
        ClickGUI.EndCustomChildWindow()
    end
end)

FeatureMgr.AddPlayerFeature(Utils.Joaat("Playertest"), "Playertest", eFeatureType.Button, "", function(This)
    -- local pPlayer = Players.GetById(This:GetPlayerIndex())
    -- if pPlayer ~= nil then

    local playerId = This:GetPlayerIndex()
    print(playerId .. "+")
    -- end
end)

FeatureMgr.AddPlayerFeature(Utils.Joaat("GHOSTPLAYER"), "与他被动", eFeatureType.Button, "", function(This)
    local playerId = This:GetPlayerIndex()

    -- if pPlayer ~= nil then
    print(playerId)
    NETWORK.SET_REMOTE_PLAYER_AS_GHOST(playerId, true)
    -- end
end)

local smbz = FeatureMgr.AddPlayerFeature(Utils.Joaat("LOOPexplodePlayer"), "实名循环爆炸", eFeatureType.Toggle,
    "", function(This)
        if This:IsToggled() then
            local playerId = This:GetPlayerIndex()
            -- print(playerId)
            local pos = Players.GetCPed(playerId).Position

            local args = CExplosionArgs.New(0, pos)

            args.EntExplosionOwner = GTA.GetLocalPed()

            GTA.AddExplosion(args)

        end
    end)

for _, hash in pairs(smbz) do
    local feature = FeatureMgr.GetFeature(hash)
    feature:RegisterCallbackTrigger(eCallbackTrigger.OnTick)
end

local YZNLQ = FeatureMgr.AddPlayerFeature(Utils.Joaat("LOOPYZNLQ"), "循环无伤原子能枪", eFeatureType.Toggle, "",
    function(This)
        if This:IsToggled() then
            local playerId = This:GetPlayerIndex()
            -- print(playerId)
            local pos = Players.GetCPed(playerId).Position

            local args = CExplosionArgs.New(70, pos)

            -- args.SizeScale = 200000000
            args.NoDamage = true
            args.NoFx = true
            -- args.EntExplosionOwner = GTA.GetLocalPed()

            GTA.AddExplosion(args)

        end
    end)

for _, hash in pairs(YZNLQ) do
    local feature = FeatureMgr.GetFeature(hash)
    feature:RegisterCallbackTrigger(eCallbackTrigger.OnTick)
end

ClickGUI.AddTab("latiao's lua", latiaolua)

