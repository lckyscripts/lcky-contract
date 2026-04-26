Config = {}

-- Selected Framework: 'qbx', 'qb', or 'esx'
Config.Framework = 'qbx'

-- Selected Target: 'ox_target' or 'qb-target'
Config.Target = 'ox_target'

-- Maximum duration a job posting can be active (in hours)
Config.MaxDuration = 72

-- NPC Configuration
Config.NPCs = {
    {
        model = `a_m_y_business_02`,
        coords = vector4(238.48, -407.97, 47.92, 345.5), -- Courthouse area example
        scenario = "WORLD_HUMAN_STAND_MOBILE"
    }
}

Bridge = {}
