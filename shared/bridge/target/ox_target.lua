if Config.Target ~= 'ox_target' then return end

if not IsDuplicityVersion() then
    -- CLIENT SIDE
    function Bridge.AddTargetEntity(entity, options)
        local formattedOptions = {}
        for _, opt in ipairs(options) do
            table.insert(formattedOptions, {
                name = opt.name,
                icon = opt.icon,
                label = opt.label,
                onSelect = function(data)
                    opt.action(data.entity)
                end,
                distance = opt.distance or 2.0
            })
        end
        exports.ox_target:addLocalEntity(entity, formattedOptions)
    end

    function Bridge.RemoveTargetEntity(entity)
        exports.ox_target:removeLocalEntity(entity)
    end
end
