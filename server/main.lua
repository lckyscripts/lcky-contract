lib.locale()

-- Database cleanup on start
MySQL.ready(function()
    MySQL.Async.execute('DELETE FROM `lcky_job_contracts` WHERE `expires_at` < NOW()', {}, function(affectedRows)
        if affectedRows > 0 then
            print(('^2[lcky-contract]^7 Cleaned up %s expired job contracts on startup.'):format(affectedRows))
        end
    end)
end)

-- Periodic database cleanup (every 1 hour)
CreateThread(function()
    while true do
        Wait(60 * 60 * 1000) -- 1 hour in milliseconds
        MySQL.Async.execute('DELETE FROM `lcky_job_contracts` WHERE `expires_at` < NOW()', {}, function(affectedRows)
            if affectedRows > 0 then
                print(('^2[lcky-contract]^7 Periodic Cleanup: Removed %s expired job contracts.'):format(affectedRows))
            end
        end)
    end
end)

-- Fetch all active jobs
lib.callback.register('lcky-contract:server:getJobs', function(source)
    local results = MySQL.query.await('SELECT * FROM `lcky_job_contracts` WHERE `expires_at` > NOW() ORDER BY `created_at` DESC', {})
    
    for i=1, #results do
        if type(results[i].expires_at) == 'number' then
            results[i].expires_at_formatted = os.date('%Y-%m-%d %H:%M', math.floor(results[i].expires_at / 1000))
        else
            results[i].expires_at_formatted = tostring(results[i].expires_at)
        end
    end
    
    return results
end)

-- Fetch jobs created by the specific player
lib.callback.register('lcky-contract:server:getMyJobs', function(source)
    local src = source
    local player = Bridge.GetPlayer(src)
    if not player then return {} end
    
    local identifier = Bridge.GetIdentifier(player)
    
    local results = MySQL.query.await('SELECT * FROM `lcky_job_contracts` WHERE `identifier` = ? AND `expires_at` > NOW() ORDER BY `created_at` DESC', {identifier})
    
    for i=1, #results do
        if type(results[i].expires_at) == 'number' then
            results[i].expires_at_formatted = os.date('%Y-%m-%d %H:%M', math.floor(results[i].expires_at / 1000))
        else
            results[i].expires_at_formatted = tostring(results[i].expires_at)
        end
    end
    
    return results
end)

-- Create a new job posting
lib.callback.register('lcky-contract:server:createJob', function(source, data)
    local src = source
    local player = Bridge.GetPlayer(src)
    if not player then return false end
    
    local identifier = Bridge.GetIdentifier(player)
    local posterName = Bridge.GetName(player)
    
    -- Format expiration
    -- Adding duration (hours) to current time
    local duration = tonumber(data.duration)
    if not duration or duration <= 0 or duration > Config.MaxDuration then
        duration = Config.MaxDuration
    end
    
    local expiresAt = os.date('%Y-%m-%d %H:%M:%S', os.time() + (duration * 3600))
    
    local insertId = MySQL.insert.await('INSERT INTO `lcky_job_contracts` (`identifier`, `poster_name`, `business_name`, `job_title`, `salary`, `salary_type`, `contact_number`, `description`, `expires_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', {
        identifier,
        posterName,
        data.businessName,
        data.jobTitle,
        tonumber(data.salary) or 0,
        data.salaryType,
        data.contactNumber,
        data.description,
        expiresAt
    })
    
    return insertId ~= nil and insertId > 0
end)

-- Update an existing job posting
lib.callback.register('lcky-contract:server:updateJob', function(source, data)
    local src = source
    local player = Bridge.GetPlayer(src)
    if not player then return false end
    
    local identifier = Bridge.GetIdentifier(player)
    
    -- First check if the job belongs to the user
    local job = MySQL.single.await('SELECT `id` FROM `lcky_job_contracts` WHERE `id` = ? AND `identifier` = ?', {data.id, identifier})
    
    if not job then return false end -- Does not exist or doesn't belong to them
    
    local duration = tonumber(data.duration)
    if not duration or duration <= 0 or duration > Config.MaxDuration then
        duration = Config.MaxDuration
    end
    
    local expiresAt = os.date('%Y-%m-%d %H:%M:%S', os.time() + (duration * 3600))
    
    local affectedRows = MySQL.update.await('UPDATE `lcky_job_contracts` SET `business_name` = ?, `job_title` = ?, `salary` = ?, `salary_type` = ?, `contact_number` = ?, `description` = ?, `expires_at` = ? WHERE `id` = ?', {
        data.businessName,
        data.jobTitle,
        tonumber(data.salary) or 0,
        data.salaryType,
        data.contactNumber,
        data.description,
        expiresAt,
        data.id
    })
    
    return affectedRows > 0
end)

-- Delete a job posting
lib.callback.register('lcky-contract:server:deleteJob', function(source, id)
    local src = source
    local player = Bridge.GetPlayer(src)
    if not player then return false end
    
    local identifier = Bridge.GetIdentifier(player)
    
    local affectedRows = MySQL.update.await('DELETE FROM `lcky_job_contracts` WHERE `id` = ? AND `identifier` = ?', {id, identifier})
    
    return affectedRows > 0
end)
