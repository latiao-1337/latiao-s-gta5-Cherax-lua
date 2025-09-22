package.path = FileMgr.GetMenuRootPath() .. "\\Lua\\?.lua;"
require("natives/natives")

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
        ClickGUI.RenderFeature(Utils.Joaat("TPPickupTOME"))
        ClickGUI.RenderFeature(Utils.Joaat("CreateRandomPed"))
        ClickGUI.RenderFeature(Utils.Joaat("Test"))
        ClickGUI.RenderFeature(Utils.Joaat("LoopTest"))
        ClickGUI.EndCustomChildWindow()
    end

    if ClickGUI.BeginCustomChildWindow("任务") then
        ClickGUI.RenderFeature(Utils.Joaat("dcqz"))
        ClickGUI.RenderFeature(Utils.Joaat("xdqz"))
        ClickGUI.RenderFeature(Utils.Joaat("mrqz"))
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
            GTA.GiveControl(GTA.GetLocalPlayerId(), ped)
            ENTITY.SET_ENTITY_COORDS(ped, pos.x, pos.y, pos.z, false, false, false)

        end)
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
            GTA.GiveControl(GTA.GetLocalPlayerId(), ped)
            WEAPON.REMOVE_ALL_PED_WEAPONS(ped)

        end)

    end

end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("PEDFREEZE"), "冻结所有ped", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then

        AllpedHandleAction(function(ped)
            TASK.CLEAR_PED_TASKS(ped)
        end)

    end

end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("Test"), "test", eFeatureType.Button, "", function(This)
    print(CPed.IsPlayer())
    print("test")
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

FeatureMgr.AddFeature(Utils.Joaat("dcqz"), "完成赌场前置", eFeatureType.Button, "", function(This)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H3OPT_ACCESSPOINTS"), -1, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H3OPT_POI"), -1, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H3OPT_BITSET1"), -1, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H3OPT_BITSET0"), -1, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H3OPT_KEYLEVELS"), 2, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H3OPT_DISRUPTSHIP"), 3, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H3OPT_MODVEH"), 3, true)
end)

FeatureMgr.AddFeature(Utils.Joaat("xdqz"), "完成小岛前置", eFeatureType.Button, "", function(This)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H4CNF_BS_ENTR"), -1, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H4CNF_BS_GEN"), -1, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H4CNF_BS_ABIL"), -1, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H4CNF_APPROACH"), -1, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H4CNF_WEAPONS"), 5, true)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_H4_MISSIONS"), -1, true)
end)

FeatureMgr.AddFeature(Utils.Joaat("mrqz"), "完成末日前置", eFeatureType.Button, "", function(This)
    STATS.STAT_SET_INT(Utils.Joaat("MP1_GANGOPS_FLOW_MISSION_PROG"), -1, true)

end)

FeatureMgr.AddFeature(Utils.Joaat("TPPickupTOME"), "传送所有拾取物到我", eFeatureType.Toggle, "",
    function(This)
        if This:IsToggled() then

            local pos = GTA.GetLocalPed().Position

            AllpickupHandleAction(function(pickup)
                GTA.GiveControl(GTA.GetLocalPlayerId(), pickup)
                ENTITY.SET_ENTITY_COORDS(pickup, pos.x, pos.y, pos.z, false, false, false)

            end)
        end

    end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

FeatureMgr.AddFeature(Utils.Joaat("CreateRandomPed"), "CreateRandomPed", eFeatureType.Toggle, "", function(This)
    if This:IsToggled() then

        local pos = GTA.GetLocalPed().Position

        GTA.CreateRandomPed(pos.x, pos.y, pos.z)

    end

end):RegisterCallbackTrigger(eCallbackTrigger.OnTick)

ClickGUI.AddPlayerTab("latiao'lua", function()

    if ClickGUI.BeginCustomChildWindow("latiao'lua Main") then
        ClickGUI.RenderFeature(Utils.Joaat("Playertest"), Utils.GetSelectedPlayer())
        ClickGUI.RenderFeature(Utils.Joaat("GHOSTPLAYER"), Utils.GetSelectedPlayer())
        ClickGUI.RenderFeature(Utils.Joaat("LOOPexplodePlayer"), Utils.GetSelectedPlayer())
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

local hashes = FeatureMgr.AddPlayerFeature(Utils.Joaat("LOOPexplodePlayer"), "循环爆炸", eFeatureType.Toggle, "",
    function(This)
        if This:IsToggled() then
        local playerId = This:GetPlayerIndex()
            local pos = PLAYER.GET_PLAYER_PED_SCRIPT_INDEX(playerId).Position
            print(pos)
             

            -- GTA.AddExplosion(CExplosionArgs.New(0,pos))
        end
    end)

for _, hash in pairs(hashes) do
    local feature = FeatureMgr.GetFeature(hash)
    feature:RegisterCallbackTrigger(eCallbackTrigger.OnTick)
end

ClickGUI.AddTab("latiao's lua", latiaolua)

