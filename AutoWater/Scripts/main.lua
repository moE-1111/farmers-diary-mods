-- Refill existing station pitchers and water depots on the authoritative host.
local PITCHER_TENTHS = 60
local function scan(class, callback)
    local objects = FindAllOf(class) or {}
    for _, obj in ipairs(objects) do
        local ok, err = pcall(function()
            if obj:IsValid() and obj:GetFullName():find('PersistentLevel', 1, true) then
                local owner = obj:GetOwner()
                if owner:IsValid() and owner:HasAuthority() then callback(obj) end
            end
        end)
        if not ok then print('[AutoWater] '..class..' error: '..tostring(err)..'\n') end
    end
end
print('[AutoWater] Loaded. Refills run on the authoritative host.\n')
LoopInGameThreadWithDelay(1000, function()
    local ok, err = pcall(function()
        scan('FDWaterSourceComponent', function(o)
            local capacity, amount = o.TankCapacity, o.TankAmount
            if capacity and amount and capacity > 0 and amount < capacity - 0.01 then
                o:AddWater(capacity - amount)
                print(string.format('[AutoWater] Well %.1f -> %.1f: %s\n', amount, o.TankAmount, o:GetFullName()))
            end
        end)
        scan('FDJamJuiceBenchComponent', function(o)
            local pitcher = o.WaterPitcher
            if pitcher and pitcher:IsValid() and o.WaterTenths < PITCHER_TENTHS then
                local before = o.WaterTenths
                o:AuthoritySetWater(PITCHER_TENTHS)
                print(string.format('[AutoWater] Jam water %d -> %d: %s\n', before, o.WaterTenths, o:GetFullName()))
            end
        end)
        scan('FDOvenBenchComponent', function(o)
            local items, amounts = o.StockItems, o.StockAmounts
            for i = 1, math.min(items:GetArrayNum(), amounts:GetArrayNum()) do
                local pitcher = items[i]
                if pitcher and pitcher:IsValid() and pitcher:GetFullName():find('BP_WaterPitcher_C ', 1, true) then
                    local amount = amounts[i]
                    if amount < PITCHER_TENTHS then
                        amounts[i] = PITCHER_TENTHS
                        print(string.format('[AutoWater] Oven water %.1f -> %.1f at slot %d: %s\n', amount, amounts[i], i, o:GetFullName()))
                    end
                end
            end
        end)
    end)
    if not ok then print('[AutoWater] Loop error: '..tostring(err)..'\n') end
end)
