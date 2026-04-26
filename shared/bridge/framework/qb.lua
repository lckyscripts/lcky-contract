if Config.Framework ~= 'qb' then return end

if IsDuplicityVersion() then
    -- SERVER SIDE
    local QBCore = exports['qb-core']:GetCoreObject()

    function Bridge.GetPlayer(src)
        return QBCore.Functions.GetPlayer(src)
    end

    function Bridge.GetIdentifier(player)
        return player.PlayerData.citizenid
    end

    function Bridge.GetName(player)
        return player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname
    end
else
    -- CLIENT SIDE
    local QBCore = exports['qb-core']:GetCoreObject()
    
    function Bridge.GetPlayerData()
        return QBCore.Functions.GetPlayerData()
    end
end
