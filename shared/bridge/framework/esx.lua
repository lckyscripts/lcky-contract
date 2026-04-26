if Config.Framework ~= 'esx' then return end

if IsDuplicityVersion() then
    -- SERVER SIDE
    local ESX = exports['es_extended']:getSharedObject()

    function Bridge.GetPlayer(src)
        return ESX.GetPlayerFromId(src)
    end

    function Bridge.GetIdentifier(player)
        return player.identifier
    end

    function Bridge.GetName(player)
        return player.getName()
    end
else
    -- CLIENT SIDE
    local ESX = exports['es_extended']:getSharedObject()
    
    function Bridge.GetPlayerData()
        return ESX.GetPlayerData()
    end
end
