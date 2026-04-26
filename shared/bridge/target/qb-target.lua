if Config.Target ~= 'qb-target' then return end

if not IsDuplicityVersion() then
    -- CLIENT SIDE
    function Bridge.AddTargetEntity(entity, options)
        local formattedOptions = {}
        for _, opt in ipairs(options) do
            table.insert(formattedOptions, {
                num = _,
                type = "client",
                icon = opt.icon,
                label = opt.label,
                action = function(ent)
                    opt.action(ent)
                end,
                targeticon = opt.icon
            })
        end
        
        exports['qb-target']:AddTargetEntity(entity, {
            options = formattedOptions,
            distance = options[1].distance or 2.0
        })
    end

    function Bridge.RemoveTargetEntity(entity)
        exports['qb-target']:RemoveTargetEntity(entity)
    end
end
