lib.locale()

local spawnedPeds = {}
local uiOpen = false

--#region NUI Bridge

local UI_LOCALE_KEYS = {
    'menu_title', 'job_center', 'view_jobs', 'view_jobs_desc', 'my_jobs', 'my_jobs_desc',
    'create_job', 'create_job_short', 'update_posting', 'delete_posting',
    'col_posting', 'col_pay', 'col_time_left', 'col_created', 'reveal_number', 'no_results_hint',
    'job_details', 'business_name', 'job_title', 'salary', 'salary_type', 'contact_number', 'description',
    'duration', 'poster', 'contact', 'expires_in', 'confirm_delete', 'confirm', 'cancel', 'save', 'close', 'copy',
    'search_placeholder', 'filter_all', 'postings_count', 'no_results', 'select_posting', 'duration_hint',
    'expired_label', 'time_day_short', 'time_hour_short', 'time_minute_short', 'currency_symbol',
    'job_created', 'job_updated', 'job_deleted', 'contact_copied', 'error_saving', 'error_loading',
    'error_timeout', 'no_active_jobs', 'no_own_jobs', 'fill_all_fields', 'invalid_salary', 'invalid_phone'
}

-- Salary types are stored in the database as their localized value, so the list must stay locale driven.
local SALARY_TYPE_KEYS = {
    'salary_type_hourly',
    'salary_type_daily',
    'salary_type_commission',
    'salary_type_shift',
    'salary_type_task'
}

-- Mirrors the column sizes of `lcky_job_contracts` (description is capped for sanity).
local LIMITS = {
    businessName = 100,
    jobTitle = 100,
    contactNumber = 50,
    description = 2000,
    salary = 999999999
}

local function Trim(value)
    if type(value) ~= 'string' then value = tostring(value or '') end
    return (value:gsub('^%s*(.-)%s*$', '%1'))
end

local function IsValidPhone(value)
    return value:match('^[%d%+%(%)%s%-%.]+$') ~= nil
end

local function BuildStrings()
    local strings = {}

    for i = 1, #UI_LOCALE_KEYS do
        local key = UI_LOCALE_KEYS[i]
        strings[key] = locale(key)
    end

    strings.invalid_duration = locale('invalid_duration'):format(Config.MaxDuration)
    strings.duration_hint = locale('duration_hint'):format(Config.MaxDuration)

    return strings
end

local function BuildSalaryTypes()
    local types = {}

    for i = 1, #SALARY_TYPE_KEYS do
        local label = locale(SALARY_TYPE_KEYS[i])
        types[i] = { value = label, label = label }
    end

    return types
end

--- Validates and normalizes the payload coming from the NUI form.
--- @return table|nil payload, string|nil error
local function ValidateJobData(data)
    if type(data) ~= 'table' then return nil, locale('fill_all_fields') end

    local payload = {
        businessName = Trim(data.businessName),
        jobTitle = Trim(data.jobTitle),
        salary = tonumber(data.salary),
        salaryType = Trim(data.salaryType),
        contactNumber = Trim(data.contactNumber),
        duration = math.floor(tonumber(data.duration) or 0),
        description = Trim(data.description)
    }

    if payload.businessName == '' or payload.jobTitle == '' or payload.contactNumber == ''
        or payload.description == '' or payload.salaryType == '' or not payload.salary then
        return nil, locale('fill_all_fields')
    end

    if #payload.businessName > LIMITS.businessName or #payload.jobTitle > LIMITS.jobTitle
        or #payload.contactNumber > LIMITS.contactNumber or #payload.description > LIMITS.description then
        return nil, locale('error_saving')
    end

    if payload.salary < 0 or payload.salary > LIMITS.salary then
        return nil, locale('invalid_salary')
    end

    if payload.duration < 1 or payload.duration > Config.MaxDuration then
        return nil, locale('invalid_duration'):format(Config.MaxDuration)
    end

    if not IsValidPhone(payload.contactNumber) then
        return nil, locale('invalid_phone')
    end

    local validType = false
    for i = 1, #SALARY_TYPE_KEYS do
        if payload.salaryType == locale(SALARY_TYPE_KEYS[i]) then
            validType = true
            break
        end
    end

    if not validType then return nil, locale('fill_all_fields') end

    return payload
end

local function CloseJobCenter()
    if not uiOpen then return end

    uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

local function OpenJobCenter()
    if uiOpen then return end

    uiOpen = true
    SetNuiFocus(true, true)

    SendNUIMessage({
        action = 'open',
        locale = BuildStrings(),
        salaryTypes = BuildSalaryTypes(),
        config = {
            maxDuration = Config.MaxDuration,
            defaultDuration = 24,
            limits = LIMITS
        }
    })
end

RegisterNUICallback('getJobs', function(_, cb)
    lib.callback('lcky-contract:server:getJobs', false, function(jobs)
        cb({ ok = true, jobs = jobs or {} })
    end)
end)

RegisterNUICallback('getMyJobs', function(_, cb)
    lib.callback('lcky-contract:server:getMyJobs', false, function(jobs)
        cb({ ok = true, jobs = jobs or {} })
    end)
end)

RegisterNUICallback('createJob', function(data, cb)
    local payload, err = ValidateJobData(data)
    if not payload then return cb({ ok = false, error = err }) end

    lib.callback('lcky-contract:server:createJob', false, function(success)
        cb({ ok = success == true })
    end, payload)
end)

RegisterNUICallback('updateJob', function(data, cb)
    local payload, err = ValidateJobData(data)
    if not payload then return cb({ ok = false, error = err }) end

    payload.id = tonumber(data.id)
    if not payload.id then return cb({ ok = false, error = locale('error_saving') }) end

    lib.callback('lcky-contract:server:updateJob', false, function(success)
        cb({ ok = success == true })
    end, payload)
end)

RegisterNUICallback('deleteJob', function(data, cb)
    local id = tonumber(data and data.id)
    if not id then return cb({ ok = false, error = locale('error_saving') }) end

    lib.callback('lcky-contract:server:deleteJob', false, function(success)
        cb({ ok = success == true })
    end, id)
end)

RegisterNUICallback('copyContact', function(data, cb)
    local number = Trim(data and data.number)

    if number ~= '' and #number <= LIMITS.contactNumber then
        lib.setClipboard(number)
        cb({ ok = true })
        return
    end

    cb({ ok = false })
end)

RegisterNUICallback('close', function(_, cb)
    CloseJobCenter()
    cb({ ok = true })
end)

-- Safety net: the panel must never keep the cursor when the player is no longer able to use it.
CreateThread(function()
    while true do
        Wait(uiOpen and 500 or 1000)

        if uiOpen and IsPedDeadOrDying(PlayerPedId(), true) then
            CloseJobCenter()
        end
    end
end)

--#endregion

--#region Job Center NPCs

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
                        OpenJobCenter()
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
        CloseJobCenter()
        CleanupNPCs()
    end
end)

CreateThread(function()
    -- Only need to create points once, onResourceStart handles restart, CreateThread handles initial player load
    CreateJobPoints()
end)

--#endregion
