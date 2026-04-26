if Config.Framework ~= 'qbx' then return end

if IsDuplicityVersion() then
    -- SERVER SIDE
    function Bridge.GetPlayer(src)
        return exports.qbx_core:GetPlayer(src)
    end

    function Bridge.GetIdentifier(player)
        return player.PlayerData.citizenid
    end

    function Bridge.GetName(player)
        return player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname
    end
else
    -- CLIENT SIDE
    function Bridge.GetPlayerData()
        return exports.qbx_core:GetPlayerData()
    end
end
