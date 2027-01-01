-- Refill station water vessels and water depots on the authoritative host.
local function scan(class, callback)
    for _, obj in ipairs(FindAllOf(class) or {}) do
        local ok, err = pcall(function()
            if obj:IsValid() and obj:GetFullName():find('PersistentLevel', 1, true) then
                local owner = obj:GetOwner()
                if owner:IsValid() and owner:HasAuthority() then callback(obj) end
            end
        end)
        if not ok then print('[AutoWater] ' .. class .. ' error: ' .. tostring(err) .. '\n') end
    end
end
local function refillPitcher(pitcher, station)
    if not pitcher or not pitcher:IsValid() or not pitcher:GetFullName():find('BP_WaterPitcher_C ', 1, true) then return end
    local vessel = pitcher.AC_ResourceVessel
    if not vessel or not vessel:IsValid() then return end
    local actual, maximum = vessel.CurrentAmount, vessel.ResourceCapacity
    if type(actual) == 'number' and type(maximum) == 'number' and maximum > 0 and actual < maximum - 0.01 then
        vessel:FillVessel(maximum - actual, {}, {})
        print(string.format('[AutoWater] %s vessel %.2f -> %.2f / %.2f\n', station, actual, vessel.CurrentAmount, maximum))
    end
    local fill, capacity = pitcher.FillAmount, pitcher.Capacity
    if type(fill) == 'number' and type(capacity) == 'number' and capacity > 0 and fill < capacity - 0.01 then
        pitcher.FillAmount = capacity
    end
end
print('[AutoWater] Loaded vessel refill version.\n')
LoopInGameThreadWithDelay(1000, function()
    scan('FDWaterSourceComponent', function(o)
        local capacity, amount = o.TankCapacity, o.TankAmount
        if capacity and amount and capacity > 0 and amount < capacity - 0.01 then o:AddWater(capacity - amount) end
    end)
    scan('FDJamJuiceBenchComponent', function(o)
        local pitcher = o.WaterPitcher
        if pitcher and pitcher:IsValid() then
            refillPitcher(pitcher, 'Jam')
            local vessel = pitcher.AC_ResourceVessel
            if vessel and vessel:IsValid() and vessel.CurrentAmount and o.WaterTenths < vessel.CurrentAmount then
                o:AuthoritySetWater(math.floor(vessel.CurrentAmount + 0.5))
            end
        end
    end)
    scan('FDOvenBenchComponent', function(o)
        local items = o.StockItems
        for i = 1, items:GetArrayNum() do refillPitcher(items[i], 'Oven') end
    end)
end)
