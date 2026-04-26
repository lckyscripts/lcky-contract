lib.locale()

local spawnedPeds = {}

-- Time formatting is now handled on the server side to ensure correct timezone parsing

local function OpenJobDetails(job)
    lib.registerContext({
        id = 'lcky_contract_job_details',
        title = job.job_title,
        menu = 'lcky_contract_view_jobs',
        onBack = function()
            lib.showContext('lcky_contract_view_jobs')
        end,
        options = {
            {
                title = locale('business_name'),
                description = job.business_name,
                icon = 'building',
                readOnly = true
            },
            {
                title = locale('poster'),
                description = job.poster_name,
                icon = 'user',
                readOnly = true
            },
            {
                title = locale('salary_label'),
                description = '$'..job.salary .. ' (' .. job.salary_type .. ')',
                icon = 'money-bill-wave',
                readOnly = true
            },
            {
                title = locale('expires_in'),
                description = job.expires_at_formatted or tostring(job.expires_at),
                icon = 'clock',
                readOnly = true
            },
            {
                title = locale('contact'),
                description = job.contact_number .. ' (Click to copy)',
                icon = 'phone',
                onSelect = function()
                    lib.setClipboard(job.contact_number)
                    lib.notify({ title = locale('menu_title'), description = locale('contact_copied'), type = 'success' })
                end
            },
            {
                title = locale('description'),
                description = job.description,
                icon = 'align-left',
                readOnly = true
            }
        }
    })
    
    lib.showContext('lcky_contract_job_details')
end

local function OpenViewJobsMenu()
    local jobs = lib.callback.await('lcky-contract:server:getJobs', false)
    
    if not jobs or #jobs == 0 then
        lib.notify({ title = locale('menu_title'), description = locale('no_active_jobs'), type = 'info' })
        return
    end
    
    local options = {}
    for i = 1, #jobs do
        local job = jobs[i]
        table.insert(options, {
            title = job.job_title .. ' - ' .. job.business_name,
            description = locale('salary_label') .. ' $' .. job.salary .. ' (' .. job.salary_type .. ')',
            icon = 'briefcase',
            onSelect = function()
                OpenJobDetails(job)
            end,
            metadata = {
                { label = locale('contact'), value = job.contact_number },
                { label = locale('poster'), value = job.poster_name }
            }
        })
    end
    
    lib.registerContext({
        id = 'lcky_contract_view_jobs',
        title = locale('view_jobs'),
        menu = 'lcky_contract_main_menu',
        options = options
    })
    
    lib.showContext('lcky_contract_view_jobs')
end

local function HandleJobForm(jobToEdit)
    local isEditing = jobToEdit ~= nil
    
    local input = lib.inputDialog(isEditing and locale('update_posting') or locale('create_dialog_title'), {
        { type = 'input', label = locale('business_name'), required = true, default = isEditing and jobToEdit.business_name or '' },
        { type = 'input', label = locale('job_title'), required = true, default = isEditing and jobToEdit.job_title or '' },
        { type = 'number', label = locale('salary'), required = true, default = isEditing and jobToEdit.salary or '', min = 0 },
        { type = 'select', label = locale('salary_type'), required = true, default = isEditing and jobToEdit.salary_type or locale('salary_type_hourly'), options = {
            { value = locale('salary_type_hourly'), label = locale('salary_type_hourly') },
            { value = locale('salary_type_daily'), label = locale('salary_type_daily') },
            { value = locale('salary_type_commission'), label = locale('salary_type_commission') },
            { value = locale('salary_type_shift'), label = locale('salary_type_shift') },
            { value = locale('salary_type_task'), label = locale('salary_type_task') }
        }},
        { type = 'input', label = locale('contact_number'), required = true, default = isEditing and jobToEdit.contact_number or '' },
        { type = 'number', label = locale('duration'), description = 'Max: ' .. Config.MaxDuration .. ' ' .. locale('hours'), required = true, default = isEditing and 24 or 24, min = 1, max = Config.MaxDuration },
        { type = 'textarea', label = locale('description'), required = true, default = isEditing and jobToEdit.description or '' }
    })
    
    if not input then return end
    
    local data = {
        businessName = input[1],
        jobTitle = input[2],
        salary = input[3],
        salaryType = input[4],
        contactNumber = input[5],
        duration = input[6],
        description = input[7]
    }
    
    if data.duration < 1 or data.duration > Config.MaxDuration then
        lib.notify({ title = locale('menu_title'), description = locale('invalid_duration'):format(Config.MaxDuration), type = 'error' })
        return
    end
    
    if isEditing then
        data.id = jobToEdit.id
        local success = lib.callback.await('lcky-contract:server:updateJob', false, data)
        if success then
            lib.notify({ title = locale('menu_title'), description = locale('job_updated'), type = 'success' })
        else
            lib.notify({ title = locale('menu_title'), description = locale('error_saving'), type = 'error' })
        end
    else
        local success = lib.callback.await('lcky-contract:server:createJob', false, data)
        if success then
            lib.notify({ title = locale('menu_title'), description = locale('job_created'), type = 'success' })
        else
            lib.notify({ title = locale('menu_title'), description = locale('error_saving'), type = 'error' })
        end
    end
end

local function OpenManageJobMenu(job)
    lib.registerContext({
        id = 'lcky_contract_manage_job',
        title = locale('manage_posting'),
        menu = 'lcky_contract_my_jobs',
        onBack = function()
            lib.showContext('lcky_contract_my_jobs')
        end,
        options = {
            {
                title = locale('update_posting'),
                description = locale('update_posting_desc'),
                icon = 'pen-to-square',
                onSelect = function()
                    HandleJobForm(job)
                end
            },
            {
                title = locale('delete_posting'),
                description = locale('delete_posting_desc'),
                icon = 'trash',
                iconColor = 'red',
                onSelect = function()
                    local alert = lib.alertDialog({
                        header = locale('delete_posting'),
                        content = locale('confirm_delete'),
                        centered = true,
                        cancel = true,
                        labels = {
                            cancel = locale('cancel'),
                            confirm = locale('confirm')
                        }
                    })
                    
                    if alert == 'confirm' then
                        local success = lib.callback.await('lcky-contract:server:deleteJob', false, job.id)
                        if success then
                            lib.notify({ title = locale('menu_title'), description = locale('job_deleted'), type = 'success' })
                        else
                            lib.notify({ title = locale('menu_title'), description = locale('error_saving'), type = 'error' })
                        end
                    else
                        lib.showContext('lcky_contract_manage_job')
                    end
                end
            }
        }
    })
    
    lib.showContext('lcky_contract_manage_job')
end

local function OpenMyJobsMenu()
    local jobs = lib.callback.await('lcky-contract:server:getMyJobs', false)
    
    if not jobs or #jobs == 0 then
        lib.notify({ title = locale('menu_title'), description = locale('no_own_jobs'), type = 'info' })
        return
    end
    
    local options = {}
    for i = 1, #jobs do
        local job = jobs[i]
        table.insert(options, {
            title = job.job_title .. ' - ' .. job.business_name,
            description = locale('expires_in') .. ' ' .. (job.expires_at_formatted or tostring(job.expires_at)),
            icon = 'file-contract',
            onSelect = function()
                OpenManageJobMenu(job)
            end
        })
    end
    
    lib.registerContext({
        id = 'lcky_contract_my_jobs',
        title = locale('my_jobs'),
        menu = 'lcky_contract_main_menu',
        options = options
    })
    
    lib.showContext('lcky_contract_my_jobs')
end

local function OpenMainMenu()
    lib.registerContext({
        id = 'lcky_contract_main_menu',
        title = locale('menu_title'),
        options = {
            {
                title = locale('create_job'),
                description = locale('create_job_desc'),
                icon = 'plus-circle',
                onSelect = function()
                    HandleJobForm()
                end
            },
            {
                title = locale('view_jobs'),
                description = locale('view_jobs_desc'),
                icon = 'list',
                onSelect = function()
                    OpenViewJobsMenu()
                end
            },
            {
                title = locale('my_jobs'),
                description = locale('my_jobs_desc'),
                icon = 'user-tie',
                onSelect = function()
                    OpenMyJobsMenu()
                end
            }
        }
    })
    
    lib.showContext('lcky_contract_main_menu')
end

local jobPoints = {}

local function CreateJobPoints()
    for k, v in ipairs(Config.NPCs) do
        local point = lib.points.new({
            coords = v.coords.xyz,
            distance = 30.0,
            npcModel = v.model,
            npcCoords = v.coords,
            npcScenario = v.scenario,
            pedId = nil
        })
        
        function point:onEnter()
            lib.requestModel(self.npcModel)
            
            local ped = CreatePed(0, self.npcModel, self.npcCoords.x, self.npcCoords.y, self.npcCoords.z - 1.0, self.npcCoords.w, false, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            FreezeEntityPosition(ped, true)
            
            if self.npcScenario then
                TaskStartScenarioInPlace(ped, self.npcScenario, 0, true)
            end
            
            self.pedId = ped
            
            Bridge.AddTargetEntity(ped, {
                {
                    name = 'lcky_contract_npc_' .. k,
                    icon = 'fas fa-briefcase',
                    label = locale('job_center') or 'Job Center',
                    action = function()
                        OpenMainMenu()
                    end,
                    distance = 2.0
                }
            })
            
            table.insert(spawnedPeds, ped)
        end
        
        function point:onExit()
            if self.pedId and DoesEntityExist(self.pedId) then
                if Bridge.RemoveTargetEntity then
                    Bridge.RemoveTargetEntity(self.pedId)
                end
                DeleteEntity(self.pedId)
                
                for i = #spawnedPeds, 1, -1 do
                    if spawnedPeds[i] == self.pedId then
                        table.remove(spawnedPeds, i)
                    end
                end
                
                self.pedId = nil
            end
        end
        
        table.insert(jobPoints, point)
    end
end

local function CleanupNPCs()
    for _, ped in ipairs(spawnedPeds) do
        if DoesEntityExist(ped) then
            if Bridge.RemoveTargetEntity then
                Bridge.RemoveTargetEntity(ped)
            end
            DeleteEntity(ped)
        end
    end
    spawnedPeds = {}
end

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        CleanupNPCs()
    end
end)

CreateThread(function()
    -- Only need to create points once, onResourceStart handles restart, CreateThread handles initial player load
    CreateJobPoints()
end)
