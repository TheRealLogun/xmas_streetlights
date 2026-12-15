local POLES = {
    'streetlight_01', 'streetlight_01b', 'streetlight_02', 'streetlight_03', 'streetlight_03b', 'streetlight_03c',
    'streetlight_03d', 'streetlight_03e', 'streetlight_04', 'streetlight_05', 'streetlight_05_b', 'streetlight_06',
    'streetlight_07a', 'streetlight_07b', 'streetlight_08', 'streetlight_09', 'streetlight_10', 'streetlight_11a',
    'streetlight_11b', 'streetlight_11c', 'streetlight_12a', 'streetlight_12b', 'streetlight_14a',
    'streetlight_15a', 'streetlight_16a', 'traffic_01a', 'traffic_01b', 'traffic_01d',
}

local TINTS    = 16
local MAX_LOD  = 500
local HIT_MS   = 150
local HIT_MOVE = 0.05
local HIT_TILT = 0.9994
local UPRIGHT  = 0.99

local POLE_INFO = {}
for _, name in ipairs(POLES) do
    POLE_INFO[joaat('prop_' .. name)] = {
        strand = joaat('xmaslights_' .. name),
        mount = Config.Decorations and XMAS_MOUNTS['prop_' .. name] or nil,
    }
end

local MOTIF_MODELS = {}
for i, name in ipairs(XMAS_MOTIFS) do
    MOTIF_MODELS[i] = joaat('xmaslights_motif_' .. name)
end

local ALL_MODELS = {}
for _, info in pairs(POLE_INFO) do ALL_MODELS[#ALL_MODELS + 1] = info.strand end
if Config.Decorations then
    for _, m in ipairs(MOTIF_MODELS) do ALL_MODELS[#ALL_MODELS + 1] = m end
end

local saved = GetResourceKvpString('xmaslights_state')
local enabled = Config.DefaultEnabled
if saved == 'on' or saved == 'off' then enabled = saved == 'on' end
local spawned = {}
local knocked = {}
local fading = {}
local step = 0

local function deleteIf(e)
    if e and DoesEntityExist(e) then DeleteEntity(e) end
end

local function removePole(pole)
    local s = spawned[pole]
    if s then
        deleteIf(s.ent)
        deleteIf(s.motif)
    end
    spawned[pole] = nil
end

local function clearAll()
    for pole in pairs(spawned) do
        removePole(pole)
    end
end

local function loadModel(model)
    if HasModelLoaded(model) then return true end
    RequestModel(model)
    local timeout = GetGameTimer() + 3000
    while not HasModelLoaded(model) do
        if GetGameTimer() > timeout then return false end
        Wait(0)
    end
    return true
end

local function upVector(e)
    local _, _, up = GetEntityMatrix(e)
    return up
end

local function isDisturbed(pole)
    return HasObjectBeenBroken(pole) or upVector(pole).z < UPRIGHT
end

local function spawnAttached(model, pole, ox, oy, oz, rz)
    if not loadModel(model) or not DoesEntityExist(pole) then return nil end
    local p = GetEntityCoords(pole)
    local e = CreateObjectNoOffset(model, p.x, p.y, p.z, false, false, false)
    if e == 0 then return nil end
    SetEntityCollision(e, false, false)
    SetEntityCanBeDamaged(e, false)
    SetEntityInvincible(e, true)
    AttachEntityToEntity(e, pole, 0, ox, oy, oz, 0.0, 0.0, rz, false, false, false, false, 2, true)
    local lod = GetEntityLodDist(pole)
    if not lod or lod <= 0 then lod = 300 end
    SetEntityLodDist(e, math.min(lod, MAX_LOD))
    if Config.FadeIn > 0 then
        SetEntityAlpha(e, 0, false)
        fading[e] = GetGameTimer()
    end
    return e
end

local function roadHeading(pole)
    local p = GetEntityCoords(pole)
    local found, node = GetClosestVehicleNode(p.x, p.y, p.z, 1, 3.0, 0)
    if not found then return 0.0 end
    local d = node - p
    if #(vector2(d.x, d.y)) < 0.5 then return 0.0 end
    return math.deg(math.atan(d.y, d.x)) - GetEntityHeading(pole)
end

local function decorate(pole, info)
    if isDisturbed(pole) then return end
    local p = GetEntityCoords(pole)
    local seed = math.floor(math.abs(p.x * 7.13 + p.y * 3.71))
    local phase = seed % TINTS
    local strand = spawnAttached(info.strand, pole, 0.0, 0.0, 0.0, 0.0)
    if not strand then return end
    SetObjectTextureVariation(strand, (phase + step) % TINTS)
    local motif
    local m = info.mount
    if m then
        local heading = m[4] or roadHeading(pole)
        motif = spawnAttached(MOTIF_MODELS[seed % #MOTIF_MODELS + 1], pole, m[1], m[2], m[3], heading)
    end
    spawned[pole] = { ent = strand, motif = motif, phase = phase, pos = p, up = upVector(pole) }
end

CreateThread(function()
    while true do
        if next(fading) then
            local now = GetGameTimer()
            for e, t0 in pairs(fading) do
                if not DoesEntityExist(e) then
                    fading[e] = nil
                else
                    local a = (now - t0) / Config.FadeIn
                    if a >= 1.0 then
                        ResetEntityAlpha(e)
                        fading[e] = nil
                    else
                        SetEntityAlpha(e, math.floor(a * 255), false)
                    end
                end
            end
            Wait(0)
        else
            Wait(100)
        end
    end
end)

CreateThread(function()
    for _, m in ipairs(ALL_MODELS) do
        loadModel(m)
    end
    while true do
        if enabled then
            local me = GetEntityCoords(PlayerPedId())
            local seen, created = {}, 0
            for _, obj in ipairs(GetGamePool('CObject')) do
                local info = POLE_INFO[GetEntityModel(obj)]
                if info and #(GetEntityCoords(obj) - me) < Config.Range then
                    seen[obj] = true
                    local s = spawned[obj]
                    if not knocked[obj] and (not s or not DoesEntityExist(s.ent)) and created < Config.SpawnPerScan then
                        if s then removePole(obj) end
                        decorate(obj, info)
                        created = created + 1
                    end
                end
            end
            for pole in pairs(spawned) do
                if not seen[pole] then
                    removePole(pole)
                end
            end
            for pole in pairs(knocked) do
                if not seen[pole] then
                    knocked[pole] = nil
                end
            end
        end
        Wait(Config.ScanInterval)
    end
end)

CreateThread(function()
    while true do
        Wait(HIT_MS)
        for pole, s in pairs(spawned) do
            if not DoesEntityExist(pole) then
                removePole(pole)
            else
                local up = upVector(pole)
                local tilt = up.x * s.up.x + up.y * s.up.y + up.z * s.up.z
                if HasObjectBeenBroken(pole) or tilt < HIT_TILT or #(GetEntityCoords(pole) - s.pos) > HIT_MOVE then
                    removePole(pole)
                    knocked[pole] = true
                end
            end
        end
    end
end)

CreateThread(function()
    while true do
        Wait(Config.TwinkleSpeed)
        step = (step + 1) % TINTS
        for _, s in pairs(spawned) do
            if DoesEntityExist(s.ent) then
                SetObjectTextureVariation(s.ent, (s.phase + step) % TINTS)
            end
        end
    end
end)

RegisterCommand(Config.Command, function()
    enabled = not enabled
    SetResourceKvp('xmaslights_state', enabled and 'on' or 'off')
    if not enabled then clearAll() end
    TriggerEvent('chat:addMessage', { args = { 'Christmas lights', enabled and 'on' or 'off' } })
end, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        clearAll()
        for _, m in ipairs(ALL_MODELS) do
            SetModelAsNoLongerNeeded(m)
        end
    end
end)
