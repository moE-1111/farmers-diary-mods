-- Base wash time in seconds. Smaller values wash faster.
local WASH_SECONDS = 0.2

print('[FastWash] Loaded; target base wash time: ' .. WASH_SECONDS .. ' seconds.\n')
LoopInGameThreadWithDelay(1000, function()
    local ok, err = pcall(function()
        local benches = FindAllOf('FDWashPackageBenchComponent')
        if not benches then return end
        for _, bench in ipairs(benches) do
            if bench:IsValid() and not bench:GetFullName():find('Default__', 1, true) then
                local old = bench.WashBaseSeconds
                if old and math.abs(old - WASH_SECONDS) > 0.001 then
                    bench.WashBaseSeconds = WASH_SECONDS
                    print(string.format('[FastWash] %s: %.3f -> %.3f seconds\n', bench:GetFullName(), old, WASH_SECONDS))
                end
            end
        end
    end)
    if not ok then print('[FastWash] Error: ' .. tostring(err) .. '\n') end
end)
