-- moneyZero.lua
-- Ustawia środki gracza (farmy gracza) na 0 przy starcie (wykonywane raz)

local MoneyZero = {}
MoneyZero.done = false

function MoneyZero:update(dt)
    if MoneyZero.done then
        return
    end

    if g_currentMission == nil or g_currentMission.player == nil then
        return
    end

    local farmId = g_currentMission.player.farmId
    if farmId == nil then
        return
    end

    local currentMoney = nil

    -- różne sposoby pobrania aktualnego stanu konta farmy (zgodnie z różnymi wersjami API)
    if g_farmManager ~= nil then
        if g_farmManager.getFarmById ~= nil then
            local f = g_farmManager:getFarmById(farmId)
            if f ~= nil then
                currentMoney = f.money or (f.getMoney ~= nil and f:getMoney()) or currentMoney
            end
        end

        if currentMoney == nil and g_farmManager.farms ~= nil then
            local f2 = g_farmManager.farms[farmId]
            if f2 ~= nil then
                currentMoney = f2.money or (f2.getMoney ~= nil and f2:getMoney()) or currentMoney
            end
        end
    end

    if currentMoney == nil and g_currentMission.getFarmMoney ~= nil then
        currentMoney = g_currentMission:getFarmMoney(farmId)
    end

    -- jeśli nie uda się pobrać salda — spróbuj odczytać bezpośrednio z mission table jako ostateczność
    if currentMoney == nil then
        if g_currentMission.farms ~= nil and g_currentMission.farms[farmId] ~= nil then
            currentMoney = g_currentMission.farms[farmId].money
        end
    end

    if currentMoney == nil then
        currentMoney = 0
    end

    if currentMoney ~= 0 then
        -- preferowane: użycie oficjalnej funkcji addMoney (może zaakceptować nil jako moneyType)
        if g_currentMission ~= nil and g_currentMission.addMoney ~= nil then
            g_currentMission:addMoney(-currentMoney, farmId, nil, true)
        else
            -- fallback: bezpośrednie ustawienie pola (może nie być idealne, ale działa w niektórych wersjach)
            if g_farmManager ~= nil and g_farmManager.farms ~= nil and g_farmManager.farms[farmId] ~= nil then
                g_farmManager.farms[farmId].money = 0
            elseif g_currentMission.farms ~= nil and g_currentMission.farms[farmId] ~= nil then
                g_currentMission.farms[farmId].money = 0
            end
        end
    end

    MoneyZero.done = true
end

addModEventListener(MoneyZero)
